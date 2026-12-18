---
name: verify-yungen-dev
description: Drive the yungen.dev static site in the local dev server and prove a page response. Use when a change can affect published HTML, CSS, or the not-found page.
---

# Verify yungen.dev

The site is a static blog. Readers open HTML pages. `scripts/verify-site.sh` starts the dev server, requests the pages, and leaves the responses on disk.

Two dev servers cannot run at once. `dev.gleam` listens on port 3000 and does not take a port argument. If port 3000 is open, the script exits. It does not kill a server it did not start.

A checkout with no vault still builds. `content/` can be empty. Home, Reviews, Photos, About, and `/404.html` still respond. Post bodies, review cards, and photo albums appear only after `gleam run -m yungen_dev/sync -- <vault>`.

## Launch

From the repo root:

```bash
mkdir -p content
scripts/verify-site.sh launch
```

Ready when the log `${YUNGEN_VERIFY_EVIDENCE:-/tmp/yungen-dev-verify}/dev.log` contains `Listening on http://127.0.0.1:3000` and `GET /` returns 200.

Launch deletes `./dist` before starting the server. A file left over from an older build would otherwise still be served. The dev server then runs `gleam run`, which writes a new `./dist`, including `dist/404.html`.

## Doctor

```bash
scripts/verify-site.sh doctor
```

Doctor passes when `GET /` returns 200, the body contains the site title `Yungen&#39;s blog`, and the pid file from this run is still alive. Run doctor before a drive whenever a request looks wrong.

## Drive

```bash
scripts/verify-site.sh drive
```

The command requests `/`, `/style.css`, `/reviews/`, `/reviews.js`, `/popup.js`, `/photos/`, `/about/`, and `/404.html`. It fails if a status is not 200, if the home page does not link `/style.css`, if Reviews does not load its scripts, or if `/404.html` is a copy of the home page.

Feature recipes are in `features/`. Follow one file at a time. `scripts/verify-site.sh drive` covers every feature in the map.

## Evidence

Responses go to `${YUNGEN_VERIFY_EVIDENCE:-/tmp/yungen-dev-verify}/<feature>/`.

Each feature directory gets `headers.txt` and `body.html` for the page request. Home also gets `style.css`. Reviews also gets `reviews.js` and `popup.js`.

A proof is the request and the response, not the final file alone. The stylesheet and script files are the side effect of the page that references them.

## Cleanup

```bash
scripts/verify-site.sh cleanup
```

Cleanup kills the process tree recorded in the pid file. It does not delete the evidence directory.

`scripts/verify-site.sh prove` launches, runs doctor, drives, cleans up, then checks that `home/body.html`, `home/style.css`, and `not-found/body.html` are still on disk.

## Helpers

`scripts/verify-site.sh` is the only helper. Subcommands are `launch`, `doctor`, `drive`, `cleanup`, and `prove`.

Keep the feature map honest with `/maintain-verification-skill` when routes or page copy change.
