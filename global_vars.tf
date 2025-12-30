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
# variable "ecs_tg_port" {
#   type = number
# }


# S3 Module Variables
variable "region" {
  description = "AWS region"
  type        = string
}

variable "bucket_name" {
  description = "Unique S3 bucket name"
  type        = string
  default = "lambda34564344_bucket1d23"
}

variable "environment" {
  description = "Environment name (dev, prod, etc.)"
  type        = string
  default     = "dev"
}
