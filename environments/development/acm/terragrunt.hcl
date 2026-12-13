include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../modules/acm"
}

dependency "route53" {
  config_path = "../route53"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
  mock_outputs = {
    zone_id   = "Z00000000000000000000"
    zone_name = "example.com"
  }
}

inputs = {
  environment  = include.root.locals.environment
  project_name = include.root.locals.project_name
  domain_name  = dependency.route53.outputs.zone_name
  zone_id      = dependency.route53.outputs.zone_id
}
