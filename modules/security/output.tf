output "instance_profile_name" {
  value       = aws_iam_instance_profile.ec2_ssm.name
  description = "EC2インスタンスに割り当てるIAMインスタンスプロファイルの名前"
}

output "ec2_role_name" {
  value       = aws_iam_role.ec2_ssm.name
  description = "EC2用IAMロールの名前"
}