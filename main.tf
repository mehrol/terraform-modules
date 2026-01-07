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

# ---------------------------------------------------------------------------------------------------
# AWS Infrastructure Deployment ECS, VPC, ALB

resource "aws_cloudwatch_log_group" "backend" {
  name              = "/ecs/backend"
  retention_in_days = 7

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [name]
  }
}

resource "aws_cloudwatch_log_group" "frontend" {
  name              = "/ecs/frontend"
  retention_in_days = 7

  lifecycle {
    prevent_destroy = false
    ignore_changes  = [name]
  }
}



# VPC Module

module "VPC" {
  source    = "./modules/aws_vpc"
}

# ALB Module

module "ALB" {
  source         = "./modules/aws_alb"
  vpc_id          = module.VPC.vpc_id
  public_subnets  = module.VPC.public_subnets
}


module "ECS_EC2" {
  source           = "./modules/aws_ecs_ec2_clusters"

  vpc_id           = module.VPC.vpc_id
  public_subnets   = module.VPC.public_subnets
  private_subnets  = module.VPC.private_subnets
  aws_region       = "ap-south-1"

  frontend_image   = "315237947124.dkr.ecr.ap-south-1.amazonaws.com/nginx/test1:frontendww"
  backend_image    = "315237947124.dkr.ecr.ap-south-1.amazonaws.com/nginx/test1:backendmm"

  backend_log_group   = aws_cloudwatch_log_group.backend.name
  frontend_log_group  = aws_cloudwatch_log_group.frontend.name

  # 👇 Plug in existing ALB
  frontend_target_group_arn = module.ALB.target_group_arn
  alb_listener_arn          = module.ALB.listener_arn
}



# ECS EC2 Module
# module "ECS_EC2" {
#   source          = "./modules/aws_ecs_ec2"
#   public_subnets  = module.VPC.public_subnets
#   private_subnets = module.VPC.private_subnets
# }

# ---------------------------------------------------------------------------------------------------
# Lambda S3, SQS and SES Module

#  module "aws_s3_bucket" {
#    source          = "./modules/aws_s3"
#    region          = var.region
#    bucket_name     = var.bucket_name
#    environment     = var.environment
# }


# module "aws_sqs_queue" {
#   source      = "./modules/aws_sqs"
#   region      = var.region
#   environment = var.environment
# }

# module "aws_dynamodb" {
#   source      = "./modules/aws_dynamodb"
#   region      = var.region
#   table_name  = var.environment
# }

# module "aws_lambda" {
#   source               = "./modules/aws_lambda_count2_S3_SQS_dynamo_SES"
#   region               = var.region
#   bucket_name          = module.aws_s3_bucket.s3_bucket_name
#   queue_name           = module.aws_sqs_queue.sqs_queue_name
#   table_name           = module.aws_dynamodb.table_name
# }

# -----------------------------------------------------------------------------------------------
# Backend Configuration
terraform {
  backend "s3" {}
}
