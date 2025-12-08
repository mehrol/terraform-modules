module "redis-server" {
  count      = contains(["dev", "qa"], var.env) ? 1 : 0
  source     = "../helm"
  name       = "redis-server"
  chart      = "redis-server"
  namespace  = var.namespace
  env        = var.env
  value      = var.value
}

module "kafka" {
  count      = var.namespace == "secops" ? 1 : 0
  source     = "../helm"
  name       = "kafka"
  chart      = "kafka"
  namespace  = var.namespace
  env        = var.env
  value      = var.value
}

#module "mongodb" {
#  count      = contains(["dev", "qa"], var.env) ? 1 : 0
#  source     = "../helm"
#  name       = "mongodb"
#  chart      = "mongodb"
#  namespace  = var.namespace
#  env        = var.env
#  value      = var.value
#}

module "postgresql" {
  count      = var.namespace == "secops" ? 1 : 0
  source     = "../helm"
  name       = "postgresql"
  chart      = "postgresql"
  namespace  = var.namespace
  env        = var.env
  value      = var.value
}

module "sonarqube" {
  count      = var.namespace == "secops" ? 1 : 0
  source     = "../helm"
  name       = "sonarqube"
  chart      = "sonarqube"
  namespace  = var.namespace
  env        = var.env
  value      = var.value
}