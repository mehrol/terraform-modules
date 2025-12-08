
module "client" {
  count      = contains(["dev", "qa"], var.env) ? 1 : 0
  source     = "../helm"
  name       = "client"
  chart      = "client"
  namespace  = var.namespace
  env        = var.env
  value      = var.value
}

module "api-gateway" {
  count      = contains(["dev", "qa"], var.env) ? 1 : 0
  source     = "../helm"
  name       = "api-gateway"
  chart      = "api-gateway"
  namespace  = var.namespace
  env        = var.env
  value      = var.value
}

module "authentication-service" {
  count      = contains(["dev", "qa"], var.env) ? 1 : 0
  source     = "../helm"
  name       = "authentication-service"
  chart      = "authentication-service"
  namespace  = var.namespace
  env        = var.env
  value      = var.value
}

module "account-management" {
  count      = contains(["dev", "qa"], var.env) ? 1 : 0
  source     = "../helm"
  name       = "account-management"
  chart      = "account-management"
  namespace  = var.namespace
  env        = var.env
  value      = var.value
}

module "notification-service" {
  count      = contains(["dev", "qa"], var.env) ? 1 : 0
  source     = "../helm"
  name       = "notification-service"
  chart      = "notification-service"
  namespace  = var.namespace
  env        = var.env
  value      = var.value
}

module "storage-service" {
  count      = contains(["dev", "qa"], var.env) ? 1 : 0
  source     = "../helm"
  name       = "storage-service"
  chart      = "storage-service"
  namespace  = var.namespace
  env        = var.env
  value      = var.value
}

module "stream-analysis" {
  count      = contains(["dev", "qa"], var.env) ? 1 : 0
  source     = "../helm"
  name       = "stream-analysis"
  chart      = "stream-analysis"
  namespace  = var.namespace
  env        = var.env
  value      = var.value
}

module "streaming-manager" {
  count      = contains(["dev", "qa"], var.env) ? 1 : 0
  source     = "../helm"
  name       = "streaming-manager"
  chart      = "streaming-manager"
  namespace  = var.namespace
  env        = var.env
  value      = var.value
}

module "nginx-ingress" {
  count      = contains(["dev", "qa"], var.env) ? 1 : 0
  source     = "../helm"
  name       = "nginx-ingress"
  chart      = "nginx-ingress"
  namespace  = var.namespace
  env        = var.env
  value      = var.value
}
