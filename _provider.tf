terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.25" # stable
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.13" # stable
    }
  }
}

# provider "kubernetes" {
#   config_path = pathexpand("~/.kube/config")
# }

# provider "helm" {
#   kubernetes {
#     config_path = pathexpand("~/.kube/config")
#   }
# }
