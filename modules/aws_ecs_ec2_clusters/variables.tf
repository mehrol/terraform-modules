variable "vpc_id" {}
variable "public_subnets" {}
variable "private_subnets" {}
variable "frontend_image" {}
variable "backend_image" {}
variable "frontend_port" { default = 80 }
variable "backend_port" { default = 5000 }
variable "aws_region" {}
variable "frontend_target_group_arn" {}
variable "alb_listener_arn" {}

variable "frontend_log_group" {
  type = string
}

variable "backend_log_group" {
  type = string
}