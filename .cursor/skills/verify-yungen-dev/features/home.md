# Home

Home is the index. It shows the site title, the nav, and the post list. With an empty `content/` directory the list is empty. After a vault sync it lists posts.

## Sub-features

- `home-title` shows the site title in the document title and the masthead.
- `home-nav` links to Home, Reviews, Photos, About, Tags, and RSS.
- `home-stylesheet` links `/style.css`, and that URL returns the stylesheet.
- `home-list` renders the post list element.

## How to get to it (user POV)

- Open `http://127.0.0.1:3000/`.

## Driving it with verify-site

Preconditions:

- `scripts/verify-site.sh doctor` passed for this run.

- **Open home.** Request the index. Run `curl -sS -D /tmp/yungen-dev-verify/home/headers.txt -o /tmp/yungen-dev-verify/home/body.html http://127.0.0.1:3000/`. The status is `HTTP/1.1 200`. The body contains `Yungen&#39;s blog`, `href="/style.css"`, `href="/reviews/"`, `href="/photos/"`, `href="/about/"`, `href="/tags/"`, `href="/rss.xml"`, and `class="post-list"`.
- **Load the stylesheet.** Request the linked file. Run `curl -sS -D /tmp/yungen-dev-verify/home/css-headers.txt -o /tmp/yungen-dev-verify/home/style.css http://127.0.0.1:3000/style.css`. The status is `HTTP/1.1 200`. The body contains `.masthead`.

## Gotchas

- The dev server injects a live-reload script. Assertions above still hold.
- An empty post list is `<ul class="post-list"></ul>`. A synced vault fills that list. Both contain `class="post-list"`.
- `/rss.xml` is a nav link. This feature does not assert the feed body.
