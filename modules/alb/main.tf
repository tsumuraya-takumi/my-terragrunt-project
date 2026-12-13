locals {
  name_prefix = "${var.project_name}-${var.environment}"

  # 証明書が渡されたときだけ HTTPS（443番）を有効にする
  https_enabled = var.certificate_arn != null

  # ホストゾーンとドメイン名が渡されたときだけ、ドメイン名で ALB にアクセスできるようにする
  dns_record_enabled = var.zone_id != null && var.domain_name != null
}

# ------------------------
# ALB
# ------------------------

resource "aws_lb" "main" {
  name               = "${local.name_prefix}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = values(var.public_subnet_ids)

  tags = {
    Name = "${local.name_prefix}-alb"
  }
}

# ------------------------
# Target Group
# ------------------------

resource "aws_lb_target_group" "app" {
  name     = "${local.name_prefix}-tg-app"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    matcher             = "200"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
  }

  tags = {
    Name = "${local.name_prefix}-tg-app"
  }
}

# ------------------------
# Listener (HTTP)
# ------------------------

# HTTPS が有効なときは 443 番へリダイレクトし、無効なときはターゲットグループへ転送する
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = local.https_enabled ? "redirect" : "forward"
    target_group_arn = local.https_enabled ? null : aws_lb_target_group.app.arn

    dynamic "redirect" {
      for_each = local.https_enabled ? [1] : []

      content {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
  }
}

# ------------------------
# Listener (HTTPS)
# ------------------------

# 証明書が渡されたときだけ作成する
resource "aws_lb_listener" "https" {
  count = local.https_enabled ? 1 : 0

  load_balancer_arn = aws_lb.main.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}

# ------------------------
# Route 53 Record (Alias)
# ------------------------

# ドメイン名（例: ttakumiaws.com）へのアクセスを ALB に向ける
# A レコードのエイリアスにすることで、ALB の IP が変わっても自動で追従し、問い合わせ料金もかからない
resource "aws_route53_record" "alb" {
  count = local.dns_record_enabled ? 1 : 0

  zone_id = var.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_lb.main.dns_name
    zone_id                = aws_lb.main.zone_id
    evaluate_target_health = true
  }
}

# ------------------------
# Security Group (ALB)
# ------------------------

resource "aws_security_group" "alb" {
  name        = "${local.name_prefix}-alb-sg"
  description = "Security group for ALB"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS が有効なときだけ 443 番を開ける
  dynamic "ingress" {
    for_each = local.https_enabled ? [1] : []

    content {
      description = "Allow HTTPS"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name_prefix}-alb-sg"
  }
}
