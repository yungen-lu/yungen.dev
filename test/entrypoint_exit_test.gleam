import shellout

pub fn sync_without_a_vault_exits_nonzero_test() {
  case
    shellout.command(
      run: "gleam",
      with: ["run", "-m", "yungen_dev/sync"],
      in: ".",
      opt: [],
    )
  {
    Ok(_) ->
      panic as "gleam run -m yungen_dev/sync with no vault exited 0. Panic in sync.main. A zero exit lets CI build from empty content and deploy it."
    Error(#(0, _)) ->
      panic as "gleam run -m yungen_dev/sync with no vault exited 0. Panic in sync.main. A zero exit lets CI build from empty content and deploy it."
    Error(_) -> Nil
  }
}
