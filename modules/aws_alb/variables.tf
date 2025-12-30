variable "vpc_id" {}
variable "public_subnets" {}
variable "ecs_tg_port" {
    type    = number
    default = 8080
}
