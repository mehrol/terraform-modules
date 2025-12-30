variable "region" {
  type        = string
  description = "AWS region"
}

variable "table_name" {
  type        = string
  description = "lambdadynamo1321-table"
}

variable "environment" {
  type    = string
  default = "dev"
}
