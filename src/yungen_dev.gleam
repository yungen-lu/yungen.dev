//// yungen.dev — build entrypoint.
////
//// Builds the static site into ./dist. Run with `gleam run`.
//// For the live-reload dev server, run `gleam run -m yungen_dev/dev`.

import blogatto
import blogatto/error
import gleam/io
import lustre/element
import simplifile
import yungen_dev/blog
import yungen_dev/page/not_found
import yungen_dev/paths

pub fn main() {
  case blogatto.build(blog.config()) {
    Ok(Nil) ->
      case write_not_found() {
        Ok(Nil) -> io.println("Site built successfully in ./dist")
        Error(err) ->
          io.println(
            "Build failed: could not write "
            <> paths.not_found_file()
            <> ": "
            <> simplifile.describe_error(err),
          )
      }
    Error(err) -> io.println("Build failed: " <> error.describe_error(err))
  }
}

/// Render the 404 page to a literal `dist/404.html`, which Blogatto's routes
/// cannot produce (they always land at `<route>/index.html`). Runs after the
/// build so Blogatto's static copy has already created `dist`.
fn write_not_found() -> Result(Nil, simplifile.FileError) {
  simplifile.write(
    to: paths.not_found_file(),
    contents: not_found.view() |> element.to_document_string,
  )
}
