variable "region" {
  description = "AWS region"
  type        = string
}

variable "queue_name" {
  description = "SQS queue name"
  type        = string
  default     = "s3events-queue"
}

variable "environment" {
  description = "Environment (dev, prod, etc.)"
  type        = string
  default     = "dev"
}

variable "delay_seconds" {
  description = "Delay in seconds for messages"
  type        = number
  default     = 0
}

variable "max_message_size" {
  description = "Maximum message size (bytes)"
  type        = number
  default     = 262144 # 256 KB
}

variable "message_retention_seconds" {
  description = "Message retention period"
  type        = number
  default     = 345600 # 4 days
}

variable "receive_wait_time_seconds" {
  description = "Long polling wait time"
  type        = number
  default     = 10
}

variable "visibility_timeout_seconds" {
  description = "Visibility timeout"
  type        = number
  default     = 30
}
