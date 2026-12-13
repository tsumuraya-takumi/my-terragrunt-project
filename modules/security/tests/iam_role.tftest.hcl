# ------------------------
# IAM Role (EC2 / SSM)
# ------------------------

mock_provider "aws" {
  override_during = plan
}

#　ロールの信頼関係が、EC2になっていること
run "role_can_be_assumed_only_by_ec2" {
  command = plan

  assert {
    condition     = jsondecode(aws_iam_role.ec2_ssm.assume_role_policy).Statement[0].Principal.Service == "ec2.amazonaws.com"
    error_message = "信頼するロールがEC2になっていません"
  }
}