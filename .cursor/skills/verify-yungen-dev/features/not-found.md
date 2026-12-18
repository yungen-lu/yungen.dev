# Not found

The not-found page is a document titled Not found. Cloudflare Pages serves `dist/404.html` for an unknown URL. The file is written by `gleam run` because Blogatto only emits `<route>/index.html`.

## Sub-features

- `not-found-file` serves the Not found document at `/404.html`.
- `not-found-distinct` is not a copy of the home page.

## How to get to it (user POV)

- On the published site, open any path that is not a page.
- Locally, open `http://127.0.0.1:3000/404.html`.

## Driving it with verify-site

Preconditions:

- `scripts/verify-site.sh doctor` passed for this run.
- Home was already saved at `/tmp/yungen-dev-verify/home/body.html` so the two bodies can be compared.

- **Open the file.** Request the document directly. Run `curl -sS -D /tmp/yungen-dev-verify/not-found/headers.txt -o /tmp/yungen-dev-verify/not-found/body.html http://127.0.0.1:3000/404.html`. The status is `HTTP/1.1 200`. The body contains `<title>Not found</title>` and `<h1>Not found</h1>`.
- **Distinct from home.** Run `cmp /tmp/yungen-dev-verify/not-found/body.html /tmp/yungen-dev-verify/home/body.html`. `cmp` exits non-zero.

## Gotchas

- `GET /missing-page/` on the dev server returns HTTP 404 with an empty body. Blogatto's dev server does not serve `404.html` for unknown paths. That empty response is not this page.
- Cloudflare uses the file for unknown URLs. Proving `/404.html` is how a local run checks the document Cloudflare will serve.
- If `dist/404.html` is missing, do not call a home-page response a pass. The published failure mode is HTTP 200 and the home page.
