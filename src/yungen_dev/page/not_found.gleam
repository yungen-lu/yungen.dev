//// The 404 page.
////
//// Not a Blogatto route: `config.route` always writes `<route>/index.html`, and
//// Cloudflare Pages only uses a literal `404.html` at the root as its not-found
//// handler. Without that file Pages falls back to the home page with a 200 (a
//// soft 404), which also hides missing assets. The build entrypoint renders this
//// view straight to `paths.not_found_file()`.

import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import yungen_dev/layout
import yungen_dev/routes

pub fn view() -> Element(Nil) {
  layout.page("Not found", "No page at this address.", [], [
    html.article([], [
      html.header([attribute.class("post-header")], [
        html.h1([], [element.text("Not found")]),
      ]),
      html.p([attribute.class("lede")], [
        element.text(
          "There is no page at this address. It may have moved, or it may never have existed.",
        ),
      ]),
      html.p([], [
        element.text("Try the "),
        html.a([attribute.href(routes.home)], [element.text("home page")]),
        element.text(", or browse "),
        html.a([attribute.href(routes.tags <> "/")], [element.text("by tag")]),
        element.text("."),
      ]),
    ]),
  ])
}
