# Production direct-upload Pages project: GitHub Actions builds the Gleam site
# and uploads ./dist via `wrangler pages deploy`. No `source` block, so Cloudflare
# never tries to build the repo itself (its build image has no Erlang/Gleam
# toolchain). `source` and `build_config` are optional in the provider and
# omitted on purpose.
#
# This is the only Pages project for the site. The earlier staging project
# (`yungen-dev-gleam-staging`, managed from the yungen.dev-gleam repo) was
# retired once prod went live, so every deploy of this project publishes
# yungen.dev directly.
#
# This manages the PROJECT only. The custom domain (yungen.dev) and its DNS stay
# out of Terraform by decision, not by omission: they were attached by hand at
# cutover and will not change again, and keeping them unmanaged means no future
# `terraform apply` can take the domain down. Bringing them in later is a
# `terraform import` away if that tradeoff ever stops being worth it. The project
# resource does not track custom domains as a managed input, so their absence
# here never perturbs a plan.
resource "cloudflare_pages_project" "site" {
  account_id        = var.cloudflare_account_id
  name              = var.project_name
  production_branch = var.production_branch
}

output "pages_url" {
  description = "The project's *.pages.dev URL. Serves the same content as the live apex domain."
  value       = "https://${var.project_name}.pages.dev"
}
