# variable "namespace" {
#   description = "Namespace to install the release into"
#   type        = string
# }


# variable "env" {
#   description = "env to install the release into"
#   type        = string
# }


# variable "manage_namespace" {
#   description = "Whether Terraform should manage (create) the namespace"
#   type        = bool
# }

# variable "value" {
#   description = "value to install the release into"
#   type        = string
# }

# variable "vpc_cidr" {
#   type = string
# }


# variable "vpc_id" {}
# variable "public_subnets" {}
variable "ecs_tg_port" {
  type = number
}
