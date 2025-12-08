# HELM Deployment for K8s Cluster

# resource "kubernetes_namespace_v1" "this" {
#   count = var.manage_namespace ? 1 : 0
#   metadata {
#     name = var.namespace
#     labels = {
#       environment = var.env
#       owner       = "terraform"
#     }
#   }

#   lifecycle {
#     prevent_destroy = true                      # don’t let TF delete namespace accidentally
#     ignore_changes  = [metadata[0].labels]
#   }
# }

#module "services" {
#  source    = "./modules/Services"
#  namespace = var.manage_namespace ? kubernetes_namespace_v1.this[0].metadata[0].name : var.namespace
#  env       = var.env
#  value     = var.value
#  manage_namespace = var.manage_namespace
#  depends_on = [kubernetes_namespace_v1.this]
#}

# module "RDS" {
#   source    = "./modules/RDS"
#   namespace = var.manage_namespace ? kubernetes_namespace_v1.this[0].metadata[0].name : var.namespace
#   env       = var.env
#   value     = var.value
#   manage_namespace = var.manage_namespace
#   depends_on = [kubernetes_namespace_v1.this]
# }


# VPC Module

module "VPC" {
  source    = "./modules/aws_vpc"
}

# ALB Module

module "ALB" {
  source         = "./modules/aws_alb"
  vpc_id          = module.VPC.vpc_id
  public_subnets  = module.VPC.public_subnets
  ecs_tg_port    = var.ecs_tg_port
}


# ECS EC2 Module
module "ECS_EC2" {
  source          = "./modules/aws_ecs_ec2"
  public_subnets  = module.VPC.public_subnets
  private_subnets = module.VPC.private_subnets
}



# Backend Configuration
terraform {
  backend "s3" {}
}
