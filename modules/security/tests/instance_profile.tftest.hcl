# ------------------------
# Instance Profile (EC2 / SSM)
# ------------------------

mock_provider "aws" {
  override_during = plan
}


# ロールに適用するポリシーがSSMのポリシーが適用されていること
run "role_has_ssm_managed_policy" {
  command = plan

  assert {
    condition     = aws_iam_role_policy_attachment.ec2_ssm.policy_arn == "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    error_message = "ロールに適用するSSMの管理ポリシーが適用されていません"
  }
}


# インスタンスプロファイルが、EC2のロールとなっていること
run "instance_profile_has_ec2_role" {
  command = plan

  assert {
    condition     = aws_iam_instance_profile.ec2_ssm.role == aws_iam_role.ec2_ssm.name
    error_message = "インスタンスプロファイルに割り当てるロールがEC2のロールではありません"
  }
}