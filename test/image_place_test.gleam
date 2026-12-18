import gleam/int
import gleam/string
import gleeunit/should
import shellout
import simplifile
import yungen_dev/image

pub fn place_uprights_an_exif_rotated_jpeg_test() {
  let dest = "build/test-oriented.webp"
  let _ = simplifile.delete(dest)
  let assert Ok(_) = image.place("test/fixtures/oriented.jpg", dest)
  let size = webp_dimensions(dest)
  case size {
    #(10, 20) -> Nil
    _ ->
      panic as {
        "oriented.jpg published as "
        <> string.inspect(size)
        <> ". The file is 20x10 pixels with EXIF orientation 6. to_webp must run `vips autorot`, not `vips copy`, or keep=none strips the tag and the photo publishes sideways."
      }
  }
}

pub fn place_leaves_an_unrotated_jpeg_alone_test() {
  let dest = "build/test-plain.webp"
  let _ = simplifile.delete(dest)
  let assert Ok(_) = image.place("test/fixtures/plain.jpg", dest)
  webp_dimensions(dest)
  |> should.equal(#(20, 10))
}

fn webp_dimensions(path: String) -> #(Int, Int) {
  let output = case
    shellout.command(run: "vipsheader", with: [path], in: ".", opt: [])
  {
    Ok(text) -> text
    Error(#(_, text)) ->
      panic as {
        "vipsheader failed ("
        <> text
        <> "). Install libvips-tools. Image publishing uses vips."
      }
  }
  let assert Ok(#(_file, rest)) = string.split_once(string.trim(output), ": ")
  let assert Ok(#(size, _)) = string.split_once(rest, " ")
  let assert Ok(#(w, h)) = string.split_once(size, "x")
  let assert Ok(width) = int.parse(w)
  let assert Ok(height) = int.parse(h)
  #(width, height)
}
