# ------------------------
# Route 53 Record (Alias)
# ------------------------

mock_provider "aws" {
  # mock のランダム値は ARN の形式チェックに通らないため、ARN 形式の値を固定する
  mock_resource "aws_lb" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:ap-northeast-1:000000000000:loadbalancer/app/test/0000000000000000"
    }
  }

  mock_resource "aws_lb_target_group" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:ap-northeast-1:000000000000:targetgroup/test/0000000000000000"
    }
  }
}

# ホストゾーンとドメイン名を渡したとき: ドメイン名の A レコード（エイリアス）が ALB を向いていること
run "alias_record_points_to_alb" {
  command = apply

  variables {
    zone_id     = "Z00000000000000000000"
    domain_name = "example.com"
  }

  assert {
    condition     = length(aws_route53_record.alb) == 1
    error_message = "ホストゾーンとドメイン名を渡したのにエイリアスレコードが作成されていません"
  }

  assert {
    condition = (
      aws_route53_record.alb[0].zone_id == var.zone_id &&
      aws_route53_record.alb[0].name == var.domain_name &&
      aws_route53_record.alb[0].type == "A"
    )
    error_message = "エイリアスレコードが指定したホストゾーン・ドメイン名の A レコードになっていません"
  }

  assert {
    condition = (
      one(aws_route53_record.alb[0].alias).name == aws_lb.main.dns_name &&
      one(aws_route53_record.alb[0].alias).zone_id == aws_lb.main.zone_id
    )
    error_message = "エイリアスレコードがモジュールの ALB を向いていません"
  }
}

# ホストゾーンとドメイン名を渡さないとき: エイリアスレコードを作らないこと
run "alias_record_is_not_created_without_zone" {
  command = plan

  assert {
    condition     = length(aws_route53_record.alb) == 0
    error_message = "ホストゾーンを渡していないのにエイリアスレコードが作成されています"
  }
}
