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
  // Every failure below panics rather than printing. A non-zero exit is what
  // makes CI's build step fail; printing and returning normally left the
  // workflow green and let it deploy whatever ./dist happened to hold.
  case blogatto.build(blog.config()) {
    Ok(Nil) -> Nil
    Error(err) -> panic as { "Build failed: " <> error.describe_error(err) }
  }

  case write_not_found() {
    Ok(Nil) -> Nil
    Error(err) ->
      panic as {
        "Build failed: could not write "
        <> paths.not_found_file()
        <> ": "
        <> simplifile.describe_error(err)
      }
  }

  io.println("Site built successfully in ./dist")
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
