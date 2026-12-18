#!/usr/bin/env bash
# Drive the local dev server and keep the captured responses.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
port=3000
base="http://127.0.0.1:${port}"
evidence="${YUNGEN_VERIFY_EVIDENCE:-/tmp/yungen-dev-verify}"
pidfile="${evidence}/dev.pid"
logfile="${evidence}/dev.log"

cd "$root"

kill_tree() {
  local pid="$1"
  local child
  for child in $(ps -o pid= --ppid "$pid" 2>/dev/null || true); do
    kill_tree "$child"
  done
  kill "$pid" 2>/dev/null || true
}

port_open() {
  curl -sf -o /dev/null --max-time 1 "${base}/"
}

launch() {
  mkdir -p "$evidence" content
  if port_open; then
    echo "port ${port} is already open. dev.gleam binds only this port, so this run will not drive a server it did not start." >&2
    exit 1
  fi
  # A previous dist can still contain a file that static/ no longer has.
  rm -rf dist
  gleam run -m yungen_dev/dev >"$logfile" 2>&1 &
  echo $! >"$pidfile"
  local _i
  for _i in $(seq 1 40); do
    if grep -q "Listening on http://127.0.0.1:${port}" "$logfile" && port_open; then
      echo "listening ${base}"
      return 0
    fi
    if ! kill -0 "$(cat "$pidfile")" 2>/dev/null; then
      echo "dev server exited before it was listening" >&2
      cat "$logfile" >&2
      exit 1
    fi
    sleep 0.25
  done
  echo "dev server did not listen on ${base}" >&2
  cat "$logfile" >&2
  exit 1
}

doctor() {
  local code
  mkdir -p "$evidence"
  code="$(curl -s -o "${evidence}/doctor-body.html" -w "%{http_code}" --max-time 5 "${base}/")"
  if [ "$code" != "200" ]; then
    echo "doctor: GET / returned ${code}" >&2
    exit 1
  fi
  if ! grep -q "Yungen&#39;s blog" "${evidence}/doctor-body.html"; then
    echo "doctor: home page is missing the site title" >&2
    exit 1
  fi
  if [ ! -f "$pidfile" ] || ! kill -0 "$(cat "$pidfile")" 2>/dev/null; then
    echo "doctor: no dev server pid from this run" >&2
    exit 1
  fi
  echo "doctor ok ${base} pid $(cat "$pidfile")"
}

save() {
  local name="$1"
  local path="$2"
  mkdir -p "${evidence}/${name}"
  curl -sS -D "${evidence}/${name}/headers.txt" -o "${evidence}/${name}/body.html" --max-time 5 "${base}${path}"
  if ! grep -q "HTTP/1.1 200" "${evidence}/${name}/headers.txt"; then
    echo "GET ${path} did not return 200. See ${evidence}/${name}/headers.txt" >&2
    exit 1
  fi
}

require_text() {
  local file="$1"
  local text="$2"
  local why="$3"
  if ! grep -F -q "$text" "$file"; then
    echo "missing '${text}' in ${file}. ${why}" >&2
    exit 1
  fi
}

require_asset() {
  local dest="$1"
  local path="$2"
  local code
  code="$(curl -sS -o "$dest" -w "%{http_code}" --max-time 5 "${base}${path}")"
  if [ "$code" != "200" ]; then
    echo "GET ${path} returned ${code}. The page links this file. The site has shipped without popup.js, reviews.js, and sidenotes.js." >&2
    exit 1
  fi
}

drive() {
  save home /
  require_text "${evidence}/home/body.html" "Yungen&#39;s blog" "The home page must show the site title."
  require_text "${evidence}/home/body.html" 'href="/style.css"' "The home page must link the stylesheet."
  require_text "${evidence}/home/body.html" 'class="post-list"' "The home page must render the post list."
  curl -sS -D "${evidence}/home/css-headers.txt" -o "${evidence}/home/style.css" --max-time 5 "${base}/style.css"
  if ! grep -q "HTTP/1.1 200" "${evidence}/home/css-headers.txt"; then
    echo "GET /style.css did not return 200. The stylesheet has been missing from a publish." >&2
    exit 1
  fi
  require_text "${evidence}/home/style.css" ".masthead" "The stylesheet must contain the masthead rule."

  save reviews /reviews/
  require_text "${evidence}/reviews/body.html" "<h1>Reviews</h1>" "The reviews index must show its heading."
  require_text "${evidence}/reviews/body.html" 'src="/reviews.js"' "The reviews page must load reviews.js."
  require_text "${evidence}/reviews/body.html" 'src="/popup.js"' "The reviews page must load popup.js."
  require_asset "${evidence}/reviews/reviews.js" /reviews.js
  require_asset "${evidence}/reviews/popup.js" /popup.js

  save photos /photos/
  require_text "${evidence}/photos/body.html" "<h1>Photos</h1>" "The photos index must show its heading."
  require_text "${evidence}/photos/body.html" "Grouped by whatever fits." "The photos index must show its lede."

  save about /about/
  require_text "${evidence}/about/body.html" 'class="post-header"' "The about page must render its article header."
  require_text "${evidence}/about/body.html" "<h1>" "The about page must have a heading."

  save not-found /404.html
  require_text "${evidence}/not-found/body.html" "<title>Not found</title>" "dist/404.html is the Cloudflare not-found page."
  require_text "${evidence}/not-found/body.html" "<h1>Not found</h1>" "dist/404.html is the Cloudflare not-found page."
  if cmp -s "${evidence}/not-found/body.html" "${evidence}/home/body.html"; then
    echo "GET /404.html returned the home page. Cloudflare serves that with HTTP 200 when dist/404.html is missing." >&2
    exit 1
  fi
  echo "drove home reviews photos about not-found"
}

cleanup() {
  if [ -f "$pidfile" ]; then
    kill_tree "$(cat "$pidfile")"
    rm -f "$pidfile"
  fi
  local _i
  for _i in $(seq 1 20); do
    if ! port_open; then
      echo "stopped"
      return 0
    fi
    sleep 0.25
  done
  echo "port ${port} is still open after cleanup" >&2
  exit 1
}

prove() {
  trap cleanup EXIT
  launch
  doctor
  drive
  trap - EXIT
  cleanup
  test -s "${evidence}/home/body.html"
  test -s "${evidence}/home/style.css"
  test -s "${evidence}/not-found/body.html"
  echo "evidence kept at ${evidence}"
}

usage() {
  echo "usage: scripts/verify-site.sh {launch|doctor|drive|cleanup|prove}" >&2
  exit 2
}

case "${1:-prove}" in
  launch) launch ;;
  doctor) doctor ;;
  drive) drive ;;
  cleanup) cleanup ;;
  prove) prove ;;
  *) usage ;;
esac
