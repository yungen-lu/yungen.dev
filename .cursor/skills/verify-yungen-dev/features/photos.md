# Photos

Photos is the gallery index. It has a heading and a lede. Albums appear after a vault sync. Without albums the page says there are no photos yet.

## Sub-features

- `photos-heading` shows the Photos heading and the lede.
- `photos-empty` shows the empty sentence when no album pages were synced.

## How to get to it (user POV)

- Choose Photos in the masthead.
- Open `http://127.0.0.1:3000/photos/`.

## Driving it with verify-site

Preconditions:

- `scripts/verify-site.sh doctor` passed for this run.

- **Open photos.** Request the index. Run `curl -sS -D /tmp/yungen-dev-verify/photos/headers.txt -o /tmp/yungen-dev-verify/photos/body.html http://127.0.0.1:3000/photos/`. The status is `HTTP/1.1 200`. The body contains `<h1>Photos</h1>` and `Grouped by whatever fits.`
- **Empty gallery.** Only when `content/` has no photo pages, the body also contains `No photos yet.` If a vault sync has albums, record that and do not treat the empty sentence as a failure of the heading.

## Gotchas

- `/photos` redirects to `/photos/`.
- Album images live under `/photos/<slug>/` after sync. This feature checks the index, not an album file.
