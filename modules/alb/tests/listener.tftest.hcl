# ------------------------
# Listener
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

# ALBからターゲットグループへHTTP(80ポート)通信ができること
run "http_listener_forwards_to_target_group" {
  command = apply

  assert {
    condition     = aws_lb_listener.http.port == 80 && aws_lb_listener.http.protocol == "HTTP"
    error_message = "リスナーが80番ポート(HTTP)で待ち受けていません"
  }

  assert {
    condition     = aws_lb_listener.http.load_balancer_arn == aws_lb.main.arn
    error_message = "リスナーがモジュールのALBに紐づいていません"
  }

  assert {
    condition = (
      aws_lb_listener.http.default_action[0].type == "forward" &&
      aws_lb_listener.http.default_action[0].target_group_arn == aws_lb_target_group.app.arn
    )
    error_message = "リスナーがモジュールのターゲットグループに転送していません"
  }
}
# HTTPS 有効時（証明書を渡したとき）: 443 番で受けてターゲットグループへ転送すること
run "https_listener_forwards_to_target_group" {
  command = apply

  variables {
    certificate_arn = "arn:aws:acm:ap-northeast-1:000000000000:certificate/00000000-0000-0000-0000-000000000000"
  }

  assert {
    condition     = length(aws_lb_listener.https) == 1
    error_message = "証明書を渡したのに443番のリスナーが作成されていません"
  }

  assert {
    condition = (
      aws_lb_listener.https[0].port == 443 &&
      aws_lb_listener.https[0].protocol == "HTTPS" &&
      aws_lb_listener.https[0].certificate_arn == var.certificate_arn
    )
    error_message = "443番のリスナーが HTTPS・指定した証明書で待ち受けていません"
  }

  assert {
    condition = (
      aws_lb_listener.https[0].default_action[0].type == "forward" &&
      aws_lb_listener.https[0].default_action[0].target_group_arn == aws_lb_target_group.app.arn
    )
    error_message = "443番のリスナーがモジュールのターゲットグループに転送していません"
  }
}

# HTTPS 有効時: 80 番へのアクセスを 443 番へリダイレクト（301）すること
run "http_listener_redirects_to_https" {
  command = apply

  variables {
    certificate_arn = "arn:aws:acm:ap-northeast-1:000000000000:certificate/00000000-0000-0000-0000-000000000000"
  }

  assert {
    condition = (
      aws_lb_listener.http.default_action[0].type == "redirect" &&
      aws_lb_listener.http.default_action[0].redirect[0].port == "443" &&
      aws_lb_listener.http.default_action[0].redirect[0].protocol == "HTTPS" &&
      aws_lb_listener.http.default_action[0].redirect[0].status_code == "HTTP_301"
    )
    error_message = "80番のリスナーが443番(HTTPS)へ301リダイレクトしていません"
  }
}

# HTTPS 無効時（証明書を渡さないとき）: 443 番のリスナーを作らないこと
run "https_listener_is_not_created_without_certificate" {
  command = plan

  assert {
    condition     = length(aws_lb_listener.https) == 0
    error_message = "証明書を渡していないのに443番のリスナーが作成されています"
  }
}
