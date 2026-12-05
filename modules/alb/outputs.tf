output "alb_sg_id" {
  value = aws_security_group.alb.id
}

output "alb_dns_name" {
  value = aws_lb.main.dns_name
}

output "target_group_arn" {
  value = aws_lb_target_group.app.arn
}


output "site_url" {
  value       = local.dns_record_enabled ? "${local.https_enabled ? "https" : "http"}://${var.domain_name}" : null
  description = "ドメイン名でアクセスする URL（エイリアスレコードを作らない場合は null）"
}
