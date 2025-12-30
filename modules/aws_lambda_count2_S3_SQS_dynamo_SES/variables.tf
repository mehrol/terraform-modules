variable "region" {
  type = string
}

variable "lambda1_name" {
  type = string
  default = "lambda-s3-triggered-sqs"
}

variable "lambda2_name" {
  type = string
  default = "lambda-sqs-triggered-dynamo-sent-email-ses"
}

# variable "bucket_name" {
#   type = string
# }

# variable "queue_name" {
#   type = string
# }

# variable "table_name" {
#   type = string
# }
variable "bucket_name" {}
variable "queue_name" {}
variable "table_name" {}
