variable "name" {
  description = "Name of the Helm release"
  type        = string
}

variable "chart" {
  description = "Path to the Helm chart"
  type        = string
}

variable "namespace" {
  description = "Namespace to install the release into"
  type        = string
}


variable "env" {
  description = "env for env"
  type        = string
}

variable "value" {
  description = "value to install the release into"
  type        = string
}