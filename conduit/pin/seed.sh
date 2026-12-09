#!/usr/bin/env bash
# Conduit seed — the API-driven fixture for the pinned pair (sl-hqf7).
#
# Registers three users and gives the app a small, cross-owned corpus:
# articles with tags, comments from OTHER users, a favorite, a follow. This
# is the future `setup.clj` :start — the app ships no seed of its own, so
# state comes in through its public API (fixture-server law: never reach
# into the app's storage).
#
# Requires: the Nitro backend running (`cd ~/dev/conduit-nitro && make run`,
# API at http://localhost:3000/api), curl, and jq. Idempotent enough for
# dev: re-running after a reset recreates everything; re-running on a
# seeded db fails the registrations (422, username/email taken) — reset
# first (see README.md beside this script).
#
# Usage: conduit/pin/seed.sh [API_BASE]     (default http://localhost:3000/api)
set -euo pipefail

API="${1:-http://localhost:3000/api}"
PASSWORD="conduit-pass1"

json() { curl -sS -f -X "$1" "$API$2" -H 'Content-Type: application/json' "${@:3}"; }

register() { # username email -> token
  json POST /users -d "{\"user\":{\"username\":\"$1\",\"email\":\"$2\",\"password\":\"$PASSWORD\"}}" \
    | jq -r .user.token
}

article() { # token title description body tags-json -> slug
  json POST /articles -H "Authorization: Token $1" \
    -d "{\"article\":{\"title\":\"$2\",\"description\":\"$3\",\"body\":\"$4\",\"tagList\":$5}}" \
    | jq -r .article.slug
}

comment() { # token slug body
  json POST "/articles/$2/comments" -H "Authorization: Token $1" \
    -d "{\"comment\":{\"body\":\"$3\"}}" | jq -r .comment.id
}

echo "seeding $API"
ALICE=$(register alice   alice@example.com)
BOB=$(register   bob     bob@example.com)
MALLORY=$(register mallory mallory@example.com)
echo "users: alice bob mallory (password: $PASSWORD)"

A1=$(article "$ALICE" "How to train your dragon" "Ever wonder how?" "Very carefully." '["dragons","training"]')
A2=$(article "$ALICE" "Dragons on a budget" "Second-hand scales" "Buy used, fly happy." '["dragons"]')
B1=$(article "$BOB"   "Bob's first post"       "Hello, Conduit"    "This is Bob writing." '["intro"]')
echo "articles: $A1 $A2 $B1"

comment "$BOB"     "$A1" "Great advice, thanks!" >/dev/null
comment "$MALLORY" "$A1" "I disagree with all of this." >/dev/null
comment "$ALICE"   "$B1" "Welcome aboard, Bob." >/dev/null
echo "comments: 2 on $A1 (bob, mallory), 1 on $B1 (alice)"

json POST "/articles/$A1/favorite" -H "Authorization: Token $BOB" >/dev/null
json POST "/profiles/alice/follow"  -H "Authorization: Token $BOB" >/dev/null
echo "social: bob favorited $A1 and follows alice"

echo "tags now: $(curl -sS "$API/tags" | jq -c .tags)"
echo "seed complete"
