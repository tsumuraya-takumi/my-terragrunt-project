# ------------------------
# Security Group
# ------------------------

mock_provider "aws" {
  override_during = plan
}

# ALBのSGが、80ポートを許可しておりその他のポートは許可されていないこと
run "alb_sg_allows_http_from_internet" {
  command = plan

  # 受信ルールが1つだけであること（80番以外が開いていない）
  assert {
    condition     = length(aws_security_group.alb.ingress) == 1
    error_message = "ALBのSGに80番以外の受信ルールがあります"
  }

  # そのルールが80番(TCP)をインターネットから許可していること
  assert {
    condition = alltrue([
      for rule in aws_security_group.alb.ingress :
      rule.from_port == 80 &&
      rule.to_port == 80 &&
      rule.protocol == "tcp" &&
      rule.cidr_blocks == tolist(["0.0.0.0/0"])
    ])
    error_message = "ALBのSGは80ポートの許可がされてません"
  }
}
# HTTPS 有効時: 80 番に加えて 443 番をインターネットから許可していること
run "alb_sg_allows_https_when_certificate_is_given" {
  command = plan

  variables {
    certificate_arn = "arn:aws:acm:ap-northeast-1:000000000000:certificate/00000000-0000-0000-0000-000000000000"
  }

  assert {
    condition     = length(aws_security_group.alb.ingress) == 2
    error_message = "ALBのSGの受信ルールが80番と443番の2つになっていません"
  }

  assert {
    condition     = toset([for rule in aws_security_group.alb.ingress : rule.from_port]) == toset([80, 443])
    error_message = "ALBのSGで80番と443番が許可されていません"
  }

  assert {
    condition = alltrue([
      for rule in aws_security_group.alb.ingress :
      rule.from_port == rule.to_port &&
      rule.protocol == "tcp" &&
      rule.cidr_blocks == tolist(["0.0.0.0/0"])
    ])
    error_message = "ALBのSGの受信ルールがインターネットからのTCP許可になっていません"
  }
}
