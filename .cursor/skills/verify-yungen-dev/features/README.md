# yungen.dev verification map

This directory is the source for driving the published site. Read this index, then follow one feature file.

## Baseline preconditions

- The dev server from this run is listening at `http://127.0.0.1:3000`.
- `scripts/verify-site.sh doctor` has passed.
- `content/` may be empty. Do not delete a vault sync to make an empty-state sentence appear.
- Do not start a second server. Port 3000 belongs to the server this run launched.

## Driving conventions

- Request paths with `curl` against `http://127.0.0.1:3000`.
- Treat each path and expected string as literal.
- Save headers and the body under `/tmp/yungen-dev-verify/<feature>/`.
- Leave those files in place during cleanup.

## Proof and skip reporting

- Record the status line and the body, not only the final screen.
- A linked stylesheet or script counts only when its own URL returns 200 and the bytes contain the expected text.
- If a synced vault removes an empty-state sentence, say so and check the stable heading instead. Do not report that empty state as verified.

## Feature entry contract

Each feature file has an H1, one opening paragraph, and these H2 headings in order: `Sub-features`, `How to get to it (user POV)`, `Driving it with verify-site`, `Gotchas`.

## Features

- [Home](./home.md) is the index, the nav, and the stylesheet.
- [Reviews](./reviews.md) is the reviews index and its scripts.
- [Photos](./photos.md) is the photos index.
- [About](./about.md) is the about page.
- [Not found](./not-found.md) is `dist/404.html`, served at `/404.html`.
