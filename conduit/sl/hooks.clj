(ns hooks
  "Scenario hooks for the Conduit baseline. One today:

   `restore-alices-articles` (sl-rwbb, the plain ownership story) —
   cleanup only. The Before notes which articles alice has (GET
   /articles?author=alice, the public API); the After lists them again and
   takes down, as alice, every one the Before did not see. It knows no
   title, no address, no binding: whatever alice published through the
   page during the scenario is gone before the next feature runs — pass or
   fail, since Afters unwind on failure (and on a runner crash, sl-vkrq) —
   and the three seeded articles return to the feed positions [1..3] that
   every other feature indexes into. It hands the scenario nothing (no
   `:provides`): the addresses are captured from alice's browser by the
   built-in step (sl-rl57). Its own failure — the API not answering at
   After time — is a hook error on the scenario, loud on every surface; the
   features after it may then see a shifted feed and say so, and the next
   run's fresh database (setup.clj, recipe A) resets whatever it left.

   Why by difference and not by the captured address: a publish that
   succeeded while the capture did not (a poll timeout) leaves an article
   nobody has the address of; the difference finds it anyway.

   The API base is resolved the way setup.clj resolves it (friction F8:
   nitro binds [::1] only and the JVM dials 127.0.0.1 first); the backend
   is already up and seeded when a Before runs, because setup.clj's :start
   wraps the whole group."
  (:require [shiftlefter.readiness :as ready]))

(def ^:private api-url "http://localhost:3000/api")

;; One of the seed's three members (pin/seed.sh); the password is the seed's.
(def ^:private alice {:email "alice@example.com" :password "conduit-pass1"})

(defn- live-api-base
  "The API base on the loopback literal that answers now (`http://[::1]:3000/api`
   under nitro): wait-for reports the address that answered as `:address`."
  []
  (let [{:keys [address port]} (ready/wait-for api-url {:deadline-ms 5000 :interval-ms 250 :connect-timeout-ms 1000})
        host (if (.contains ^String address ":") (str "[" address "]") address)]
    (str "http://" host ":" port "/api")))

(defn- http!
  "One JSON call → {:status n :body s}. `json` nil sends no body."
  [method url json token]
  (let [conn (doto ^java.net.HttpURLConnection (.openConnection (java.net.URL. ^String url))
               (.setConnectTimeout 5000)
               (.setReadTimeout 10000)
               (.setRequestMethod method)
               (.setRequestProperty "Content-Type" "application/json"))]
    (when token (.setRequestProperty conn "Authorization" (str "Token " token)))
    (when json
      (.setDoOutput conn true)
      (with-open [out (.getOutputStream conn)]
        (.write out (.getBytes ^String json "UTF-8"))))
    (let [status (.getResponseCode conn)
          body (with-open [in (if (< status 400) (.getInputStream conn) (.getErrorStream conn))]
                 (when in (slurp in)))]
      {:status status :body body})))

(defn- json-strings
  "Every string value of key `k` in a JSON body, in order (the API
   pretty-prints, so whitespace is allowed)."
  [body k]
  (map second (re-seq (re-pattern (str "\"" k "\"\\s*:\\s*\"([^\"]+)\"")) (or body ""))))

(defn- fail! [msg data] (throw (ex-info msg (assoc data :hook "restore-alices-articles"))))

(defn- alices-slugs
  "The slugs of every article alice has right now, through the public API."
  [api]
  (let [r (http! "GET" (str api "/articles?author=alice&limit=100") nil nil)]
    (when-not (<= 200 (:status r) 299)
      (fail! "listing alice's articles failed" {:response r}))
    (set (json-strings (:body r) "slug"))))

(defn- login!
  "alice's token, through POST /users/login."
  [api]
  (let [r (http! "POST" (str api "/users/login")
                 (str "{\"user\":{\"email\":\"" (:email alice) "\",\"password\":\"" (:password alice) "\"}}")
                 nil)
        token (first (json-strings (:body r) "token"))]
    (or token (fail! "logging alice in failed" {:response r}))))

(defn- take-down!
  "Take one article down as alice (HTTP DELETE on /articles/<slug>)."
  [api token slug]
  (let [r (http! "DELETE" (str api "/articles/" slug) nil token)]
    (when-not (<= 200 (:status r) 299)
      (fail! "taking an article down failed" {:slug slug :response r}))))

(def hooks
  [{:name "restore-alices-articles"
    ;; namespaced: machinery for the After, outside the data plane
    :before (fn [_] {:conduit/alices-articles (alices-slugs (live-api-base))})
    :after (fn [{:keys [ctx]}]
             ;; No baseline means the Before never ran, so nothing was
             ;; published under it: nothing to remove.
             (when-let [before (:conduit/alices-articles ctx)]
               (let [api (live-api-base)
                     extra (remove before (alices-slugs api))]
                 (when (seq extra)
                   (let [token (login! api)]
                     (doseq [slug extra] (take-down! api token slug))))))
             nil)}])
