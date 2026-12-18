# About

About is the standalone page. Without `pages/about.md` the heading is About and the body is empty. After a vault sync the heading and body come from that note.

## Sub-features

- `about-page` returns the about article.
- `about-fallback` uses the heading About when the note is absent.

## How to get to it (user POV)

- Choose About in the masthead.
- Open `http://127.0.0.1:3000/about/`.

## Driving it with verify-site

Preconditions:

- `scripts/verify-site.sh doctor` passed for this run.

- **Open about.** Request the page. Run `curl -sS -D /tmp/yungen-dev-verify/about/headers.txt -o /tmp/yungen-dev-verify/about/body.html http://127.0.0.1:3000/about/`. The status is `HTTP/1.1 200`. The body contains `class="post-header"` and an `<h1>`.
- **Fallback heading.** Only when `pages/about.md` is absent, the body contains `<h1>About</h1>`. If the note exists, record its heading instead of requiring About.

## Gotchas

- `/about` redirects to `/about/`.
- The page loads `/popup.js`. A missing popup file is a reviews-feature failure as well, because both pages use that URL.
