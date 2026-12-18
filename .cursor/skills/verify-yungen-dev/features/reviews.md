# Reviews

Reviews is the index of film, book, and other notes. The page loads `reviews.js` and `popup.js`. Cards appear after a vault sync. The heading and the script tags are there either way.

## Sub-features

- `reviews-heading` shows the Reviews heading.
- `reviews-scripts` references `/reviews.js` and `/popup.js`, and both URLs return 200.

## How to get to it (user POV)

- Choose Reviews in the masthead.
- Open `http://127.0.0.1:3000/reviews/`.

## Driving it with verify-site

Preconditions:

- `scripts/verify-site.sh doctor` passed for this run.

- **Open reviews.** Request the index. Run `curl -sS -D /tmp/yungen-dev-verify/reviews/headers.txt -o /tmp/yungen-dev-verify/reviews/body.html http://127.0.0.1:3000/reviews/`. The status is `HTTP/1.1 200`. The body contains `<h1>Reviews</h1>`, `src="/reviews.js"`, and `src="/popup.js"`.
- **Load the scripts.** Request each file. Run `curl -sS -o /tmp/yungen-dev-verify/reviews/reviews.js -w "%{http_code}" http://127.0.0.1:3000/reviews.js` and the same for `http://127.0.0.1:3000/popup.js`. Both commands print `200`.

## Gotchas

- A request to `/reviews` without the trailing slash is a redirect to `/reviews/`. Follow it or request the slash form.
- Card text depends on the vault sync. Do not require a card title on an empty `content/` directory.
