(ns setup
  "Run-level orchestration for the Conduit baseline (sl-gvo7).

   Owns the BACKEND only. The Angular dev server is a human's to run (the
   pin README's recipe): `cd ~/dev/conduit-angular && bun run start`. :start
   refuses to proceed if :4200 does not answer, naming that command.

   Reset is recipe A from pin/README.md — a fresh SQLite file, no
   deletion: stop whatever listens on the API port, point DATABASE_URL at a
   new file under .conduit-db/, `bun run db:push`, start `bun run dev` with
   the Makefile's dev JWT secret, wait for /api/tags, then seed through the
   public API: first the pagination corpus (below), then the ruled baseline,
   pin/seed.sh. :stop kills the backend it
   started. The frontend keeps running across runs."
  (:require [clojure.java.io :as io]
            [clojure.java.shell :as sh]
            [clojure.string :as str]
            ;; Dials every address of a hostname (sl-xiur): localhost is
            ;; 127.0.0.1 AND ::1, and the JVM alone tries only the first.
            [shiftlefter.readiness :as ready]))

;; ---------------------------------------------------------------------------
;; Where things are (env overrides for a differently laid-out machine)
;; ---------------------------------------------------------------------------

(def ^:private nitro-dir
  (or (System/getenv "CONDUIT_NITRO_DIR")
      (str (System/getProperty "user.home") "/dev/conduit-nitro")))

;; `ng serve` and `nitro dev` bind [::1] only, and the JVM resolves "localhost"
;; to 127.0.0.1 first and dials only that (friction log F8). The framework's
;; readiness helper dials every address of the host and hands back the one
;; that answered, so the API base below is rewritten to the live literal once
;; the backend is up (`live-api-base`) and every later call dials that.
(def ^:private api-port 3000)
(def ^:private frontend-port 4200)
(def ^:private frontend-url (str "http://localhost:" frontend-port "/"))
(def ^:private api-url (str "http://localhost:" api-port "/api"))
;; What seed.sh (curl) is told; curl resolves either family.
(def ^:private api-base-for-curl api-url)

;; The ruled seed. Resolved from THIS FILE's location (*file* at load time),
;; not from cwd and not from an env var: under the warm daemon the JVM keeps
;; the environment it was started with, so a `VAR=x sl run` override never
;; arrives (friction log F10). conduit/sl/setup.clj -> conduit/pin/seed.sh.
(def ^:private seed-script
  (or (System/getenv "CONDUIT_SEED")
      (.getCanonicalPath (io/file (.getParentFile (io/file *file*)) "../pin/seed.sh"))))

;; The backend Makefile's dev secret (`make run`); not a secret of ours.
(def ^:private jwt-secret "dxLmhnE0pRY2+vUlu+i5Pxh8LTxLBTgBWdp82W74mMs=")

;; ---------------------------------------------------------------------------
;; Small helpers
;; ---------------------------------------------------------------------------

(defn- http-get
  "GET url → {:status n :body s}, or nil when nothing answers."
  [url timeout-ms]
  (try
    (let [conn (doto ^java.net.HttpURLConnection (.openConnection (java.net.URL. url))
                 (.setConnectTimeout timeout-ms)
                 (.setReadTimeout timeout-ms)
                 (.setRequestMethod "GET"))
          status (.getResponseCode conn)
          body (with-open [in (if (< status 400) (.getInputStream conn) (.getErrorStream conn))]
                 (when in (slurp in)))]
      {:status status :body body})
    (catch Exception _ nil)))

(defn- http-post
  "POST json to url (Authorization: Token when token) → {:status n :body s},
   or nil when nothing answers."
  [url json token timeout-ms]
  (try
    (let [conn (doto ^java.net.HttpURLConnection (.openConnection (java.net.URL. url))
                 (.setConnectTimeout timeout-ms)
                 (.setReadTimeout timeout-ms)
                 (.setRequestMethod "POST")
                 (.setDoOutput true)
                 (.setRequestProperty "Content-Type" "application/json"))]
      (when token (.setRequestProperty conn "Authorization" (str "Token " token)))
      (with-open [out (.getOutputStream conn)]
        (.write out (.getBytes ^String json "UTF-8")))
      (let [status (.getResponseCode conn)
            body (with-open [in (if (< status 400) (.getInputStream conn) (.getErrorStream conn))]
                   (when in (slurp in)))]
        {:status status :body body}))
    (catch Exception _ nil)))

(defn- wait-until
  "Poll pred every interval-ms until truthy or timeout-ms; returns the value or nil."
  [pred timeout-ms interval-ms]
  (let [deadline (+ (System/currentTimeMillis) timeout-ms)]
    (loop []
      (or (pred)
          (when (< (System/currentTimeMillis) deadline)
            (Thread/sleep interval-ms)
            (recur))))))

(defn- fail! [msg data] (throw (ex-info msg (assoc data :setup "conduit"))))

(defn- require-frontend!
  "The Angular dev server must already answer on :4200 on SOME loopback
   address (it binds [::1] only). ready/wait-for tries every address of
   `localhost`; its own error names each one tried, so re-throw with the
   recipe added rather than hiding that detail."
  []
  (try
    (ready/wait-for frontend-url {:deadline-ms 2000 :interval-ms 250})
    (catch clojure.lang.ExceptionInfo e
      (fail! (str "Conduit frontend is not answering on port " frontend-port
                  " — start it first: cd ~/dev/conduit-angular && bun run start ("
                  (ex-message e) ")")
             (ex-data e)))))

(defn- require-dir! [dir]
  (when-not (.isDirectory (io/file dir))
    (fail! (str "Conduit backend clone not found at " dir
                " (set CONDUIT_NITRO_DIR; see pin/README.md § The pin)")
           {:dir dir})))

(defn- stop-port-listeners!
  "Kill whatever listens on the API port — a previous run's backend, or a
   `make run` left in a terminal. The port is the pinned API port; this is a
   lab project and the README says so."
  [port]
  (let [{:keys [out]} (sh/sh "lsof" "-ti" (str "tcp:" port))
        pids (remove str/blank? (str/split-lines (or out "")))]
    (doseq [pid pids] (sh/sh "kill" pid))
    (when (seq pids)
      (wait-until #(empty? (filter :answers? (:addresses (ready/probe api-url {:connect-timeout-ms 500}))))
                  10000 250))
    (vec pids)))

(defn- fresh-db-url []
  (let [dir (doto (io/file ".conduit-db") .mkdirs)
        f (io/file dir (str "conduit-" (System/currentTimeMillis) ".db"))]
    (str "file:" (.getAbsolutePath f))))

(defn- bun!
  "Run `bun <args>` in the backend clone with DATABASE_URL set; throw on non-zero."
  [db-url & args]
  (let [{:keys [exit out err]} (apply sh/sh "bun" (concat args [:dir nitro-dir
                                                                 :env (assoc (into {} (System/getenv))
                                                                             "DATABASE_URL" db-url)]))]
    (when-not (zero? exit)
      (fail! (str "bun " (str/join " " args) " failed (exit " exit ")") {:out out :err err}))
    out))

(defn- start-backend!
  "Start `bun run dev` in the backend clone against db-url; returns the Process."
  [db-url]
  (let [log (io/file ".conduit-db" "nitro.log")
        pb (doto (ProcessBuilder. ["bun" "run" "dev"])
             (.directory (io/file nitro-dir))
             (.redirectErrorStream true)
             (.redirectOutput log))]
    (doto (.environment pb)
      (.put "DATABASE_URL" db-url)
      (.put "JWT_SECRET" jwt-secret))
    (.start pb)))

(defn- destroy-tree! [^Process proc]
  (let [^java.lang.ProcessHandle handle (.toHandle proc)]
    (doseq [^java.lang.ProcessHandle h (iterator-seq (.iterator (.descendants handle)))]
      (.destroy h))
    (.destroy proc)
    (when-not (.waitFor proc 5 java.util.concurrent.TimeUnit/SECONDS)
      (.destroyForcibly proc))))

(defn- live-api-base
  "The API base on the loopback literal that answers right now
   (`http://[::1]:3000/api` under nitro), or nil while nothing listens.
   wait-for reports the address that answered as `:address`."
  []
  (try (let [{:keys [address port]} (ready/wait-for api-url {:deadline-ms 0 :interval-ms 0 :connect-timeout-ms 1000})
             host (if (str/includes? address ":") (str "[" address "]") address)]
         (str "http://" host ":" port "/api"))
       (catch clojure.lang.ExceptionInfo _ nil)))

(defn- api-empty?
  "GET /tags answers with an empty tag list. The API pretty-prints, so match
   with whitespace allowed, not a compact substring."
  []
  (some->> (live-api-base)
           (#(http-get (str % "/tags") 1000))
           :body
           (re-find #"\"tags\"\s*:\s*\[\s*\]")))

(defn- seed! []
  (let [script (io/file seed-script)]
    (when-not (.canExecute script)
      (fail! (str "seed script not found or not executable: " (.getAbsolutePath script)
                  " (set CONDUIT_SEED)") {:seed seed-script}))
    (let [{:keys [exit out err]} (sh/sh (.getAbsolutePath script) api-base-for-curl)]
      (when-not (zero? exit)
        (fail! "seed.sh failed" {:exit exit :out out :err err}))
      out)))

;; ---------------------------------------------------------------------------
;; The pagination corpus (Chair ruling 2026-10-22 on sl-gvo7: setup.clj MAY
;; seed beyond the ruled 3/3 so our pagination scenarios have more than one
;; page to turn — "we care about proving value of ShiftLefter more than
;; anything Conduit-shaped"). README § Seed size declares the numbers.
;;
;; Seeded BEFORE seed.sh so the corpus is OLDER than the baseline: the feed
;; sorts newest first, so the three seeded articles keep positions [1..3] on
;; every surface and every index the other features rely on still holds.
;; seed.sh registers the three subjects itself, so the corpus has its own
;; author, `paginator`, who is not a subject.
;; ---------------------------------------------------------------------------

(def ^:private pagination-author "paginator")
(def ^:private pagination-articles 12)   ; tag view 10 + 2; global feed 3 + 12 = 10 + 5

(defn- seed-pagination!
  "Register the pagination author and publish the corpus through the public
   API; returns the article count."
  []
  (let [api (or (live-api-base) (fail! "pagination seed: API not answering" {:url api-url}))
        reg (http-post (str api "/users")
                       (str "{\"user\":{\"username\":\"" pagination-author
                            "\",\"email\":\"" pagination-author "@example.com"
                            "\",\"password\":\"conduit-pass1\"}}")
                       nil 10000)
        token (some->> reg :body (re-find #"\"token\"\s*:\s*\"([^\"]+)\"") second)]
    (when-not token
      (fail! "pagination seed: registering the author failed" {:response reg}))
    (doseq [i (range 1 (inc pagination-articles))]
      (let [n (format "%02d" i)
            r (http-post (str api "/articles")
                         (str "{\"article\":{\"title\":\"Pagination article " n
                              "\",\"description\":\"Filler " n " of " pagination-articles
                              "\",\"body\":\"Exists so the feed has a second page."
                              "\",\"tagList\":[\"pagination\"]}}")
                         token 10000)]
        (when-not (some-> r :status (< 300))
          (fail! (str "pagination seed: article " n " failed") {:response r}))))
    pagination-articles))

;; ---------------------------------------------------------------------------
;; The group
;; ---------------------------------------------------------------------------

(declare kill-after-seed!)

(defn- start-conduit
  [_config]
  (require-frontend!)
  (require-dir! nitro-dir)
  (let [killed (stop-port-listeners! api-port)
        db-url (fresh-db-url)]
    (bun! db-url "run" "db:push")
    (let [proc (start-backend! db-url)]
      (try
        (when-not (wait-until api-empty? 60000 500)
          (fail! (str "backend did not answer empty on port " api-port " within 60s; see .conduit-db/nitro.log")
                 {:db-url db-url}))
        (let [corpus (seed-pagination!)
              seed-out (seed!)]
          ;; To the ERROR stream (sl-c809): stdout is the --edn data stream,
          ;; and a project print there sits ahead of the summary form.
          (binding [*out* *err*]
            (println (str "[conduit setup] reset -> " db-url
                          (when (seq killed) (str " (stopped pids " (str/join "," killed) ")"))))
            (println (str "[conduit setup] pagination corpus: " corpus " articles by " pagination-author " (older than the baseline)"))
            (println (str "[conduit setup] " (last (remove str/blank? (str/split-lines seed-out))))))
          (kill-after-seed! proc))
        (catch Throwable t
          (destroy-tree! proc)
          (throw t)))
      {:stop (fn [] (destroy-tree! proc))})))

;; ---------------------------------------------------------------------------
;; The acceptance-only kill knob (sl-c809, Tower's pin P4)
;; ---------------------------------------------------------------------------
;;
;; The dead-application acceptance runs need the app to die AFTER :start has
;; seeded it and BEFORE the derived-denials matrix runs. A file named
;; `.conduit-kill` beside this file, holding the word `frontend` or `backend`,
;; stops that process at the end of :start. INERT without the file: an
;; ordinary run never reads it. A FILE, not an environment variable, because
;; the warm daemon keeps the environment it was started with (friction F10).
;; The file is local and uncommitted (gitignored); the acceptance record shows
;; it absent at the end.

(def ^:private kill-file
  (io/file (.getParentFile (io/file *file*)) ".conduit-kill"))

(defn- kill-after-seed!
  "Read `.conduit-kill` beside this file (when it exists) and stop the named
   process: `frontend` kills the :4200 listener (a human's `bun run start`;
   restart it after), `backend` kills the backend this :start just launched.
   Says so on the error stream. Any other content is a setup error."
  [proc]
  (when (.exists ^java.io.File kill-file)
    (let [what (str/trim (slurp kill-file))]
      (binding [*out* *err*]
        (println (str "[conduit setup] .conduit-kill: stopping the " what " after the seed (acceptance only)")))
      (case what
        "frontend" (stop-port-listeners! frontend-port)
        "backend" (destroy-tree! proc)
        (fail! (str ".conduit-kill must say frontend or backend, not " (pr-str what)) {:file (str kill-file)})))))

(def setups
  [{:label    "conduit"
    :start    start-conduit
    :features ["features/visitor.feature"
               "features/auth.feature"
               "features/editor.feature"
               "features/article.feature"
               "features/ownership.feature"
               "features/social.feature"
               "features/settings.feature"
               "features/pagination.feature"]}])
