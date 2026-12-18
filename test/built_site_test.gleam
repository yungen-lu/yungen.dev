import gleam/int
import gleam/list
import gleam/string
import shellout
import simplifile

pub fn built_site_contains_not_found_page_and_frontend_assets_test() {
  let _ = simplifile.delete_all(["dist"])
  let assert Ok(_) = simplifile.create_directory_all("content")
  case shellout.command(run: "gleam", with: ["run"], in: ".", opt: []) {
    Ok(_) -> Nil
    Error(#(code, output)) ->
      panic as {
        "gleam run exited "
        <> int.to_string(code)
        <> ". The build entrypoint must leave ./dist in place only when it exits 0. "
        <> output
      }
  }

  let files = [
    "dist/404.html", "dist/style.css", "dist/sidenotes.js", "dist/popup.js",
    "dist/reviews.js", "dist/index.html", "dist/reviews/index.html",
  ]
  let missing =
    list.filter(files, fn(path) {
      case simplifile.is_file(path) {
        Ok(True) -> False
        _ -> True
      }
    })
  case missing {
    [] -> Nil
    _ ->
      panic as {
        "gleam run did not write "
        <> string.join(missing, ", ")
        <> ". dist/404.html is the Cloudflare not-found page. Without it, unknown URLs are the home page with HTTP 200. style.css, sidenotes.js, popup.js, and reviews.js are the frontend assets. The site has shipped without them."
      }
  }

  let assert Ok(not_found) = simplifile.read("dist/404.html")
  let assert Ok(home) = simplifile.read("dist/index.html")
  let assert Ok(reviews) = simplifile.read("dist/reviews/index.html")
  case string.contains(not_found, "Not found"), not_found == home {
    True, False -> Nil
    _, _ ->
      panic as "dist/404.html must be the site's not-found page and must not be a copy of dist/index.html. Cloudflare Pages serves index.html with HTTP 200 when 404.html is missing."
  }
  case string.contains(home, "/style.css") {
    True -> Nil
    False ->
      panic as "dist/index.html must link /style.css. The published home page has shipped without the stylesheet."
  }
  case
    string.contains(reviews, "/reviews.js"),
    string.contains(reviews, "/popup.js")
  {
    True, True -> Nil
    _, _ ->
      panic as "dist/reviews/index.html must load /reviews.js and /popup.js."
  }
}
