import gleam/http/request
import gleam/string
import yungen_dev/github
import yungen_dev/wikipedia

pub fn wikipedia_annotation_request_names_this_site_test() {
  let assert Ok(req) =
    wikipedia.summary_request("https://en.wikipedia.org/wiki/Kubernetes")
  assert_annotation_user_agent(request.get_header(req, "user-agent"))
}

pub fn github_annotation_request_names_this_site_test() {
  let assert Ok(req) = github.repo_request("https://github.com/traefik/traefik")
  assert_annotation_user_agent(request.get_header(req, "user-agent"))
}

fn assert_annotation_user_agent(header: Result(String, Nil)) -> Nil {
  let message =
    "Annotation fetches must send constant.http_user_agent, a User-Agent containing https://yungen.dev. Wikipedia and GitHub return 403 for an empty or generic User-Agent, and the link popup is dropped."
  case header {
    Ok(value) ->
      case string.contains(value, "https://yungen.dev") {
        True -> Nil
        False -> panic as { message <> " Sent: " <> value }
      }
    Error(_) -> panic as message
  }
}
