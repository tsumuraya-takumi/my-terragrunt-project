variable "environment" {
  type = string
}

variable "project_name" {
  type = string
}

variable "vpc_id" {
  type        = string
  description = "ALBを配置するVPC ID"
}

variable "public_subnet_ids" {
  type        = map(string)
  description = "ALBを配置するPublicサブネットID（AZ名をキーにしたmap）"
}

variable "certificate_arn" {
  type        = string
  default     = null
  description = "HTTPS リスナーで使う ACM 証明書の ARN（未指定なら HTTP のみ）"
}


variable "zone_id" {
  type        = string
  default     = null
  description = "ALB へのエイリアスレコードを作る Route 53 ホストゾーンの ID（未指定ならレコードを作らない）"
}

variable "domain_name" {
  type        = string
  default     = null
  description = "ALB に向けるドメイン名（未指定ならレコードを作らない）"
}
