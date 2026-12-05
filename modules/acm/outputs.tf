output "certificate_arn" {
  # aws_acm_certificate ではなく validation の方から取ることで、
  # 「検証が終わった証明書」の ARN だけを ALB に渡せる
  value       = aws_acm_certificate_validation.alb_cert.certificate_arn
  description = "検証済みの証明書の ARN（ALB の 443 番リスナーで使う）"
}
