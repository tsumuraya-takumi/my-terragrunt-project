include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../../../modules/alb"
}

dependency "network" {
  config_path = "../network"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
  mock_outputs = {
    vpc_id            = "vpc-00000000000000000"
    public_subnet_ids = { "ap-northeast-1a" = "subnet-00000000000000000", "ap-northeast-1c" = "subnet-00000000000000001" }
  }
}

dependency "acm" {
  config_path = "../acm"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
  mock_outputs = {
    certificate_arn = "arn:aws:acm:ap-northeast-1:000000000000:certificate/00000000-0000-0000-0000-000000000000"
  }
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
  environment       = include.root.locals.environment
  project_name      = include.root.locals.project_name
  vpc_id            = dependency.network.outputs.vpc_id
  public_subnet_ids = dependency.network.outputs.public_subnet_ids
  certificate_arn   = dependency.acm.outputs.certificate_arn
  zone_id           = dependency.route53.outputs.zone_id
  domain_name       = dependency.route53.outputs.zone_name
}
