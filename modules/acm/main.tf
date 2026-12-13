locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

# ------------------------
# ACM
# ------------------------

# ① 証明書を申請する（DNS 検証）
resource "aws_acm_certificate" "alb_cert" {
  domain_name       = var.domain_name
  validation_method = "DNS"

  tags = {
    Name = "${local.name_prefix}-acm"
  }

  # 証明書の再作成時にダウンタイムを防ぐ（古いものを残しつつ新しいものを作る）
  lifecycle {
    create_before_destroy = true
  }
}

# ② ACM が指定した検証用の CNAME を Route 53 に作る
resource "aws_route53_record" "alb_cert_validation" {
  # domain_validation_options はドメインごとに1つ入っているので、ドメイン名をキーにした map に変換する
  for_each = {
    for dvo in aws_acm_certificate.alb_cert.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  zone_id         = var.zone_id
  name            = each.value.name
  type            = each.value.type
  records         = [each.value.record]
  ttl             = 60
  allow_overwrite = true # 同じ検証レコードがすでにある場合（作り直したときなど）は上書きする
}

# ③ 検証が完了するまで待つ
resource "aws_acm_certificate_validation" "alb_cert" {
  certificate_arn         = aws_acm_certificate.alb_cert.arn
  validation_record_fqdns = [for record in aws_route53_record.alb_cert_validation : record.fqdn]
}
