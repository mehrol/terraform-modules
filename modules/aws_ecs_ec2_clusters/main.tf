############################
# ECS EC2 AMI & IAM
############################

data "aws_ami" "ecs" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["amzn2-ami-ecs-hvm-*-x86_64-ebs"]
  }
}

data "aws_iam_role" "ecs_instance_role" {
  name = "ecsInstanceRole"
}

resource "aws_iam_instance_profile" "ecs" {
  name = "ecsInstanceProfile"
  role = data.aws_iam_role.ecs_instance_role.name
}

resource "aws_iam_role_policy_attachment" "ecs_instance_ecr" {
  role       = data.aws_iam_role.ecs_instance_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

data "aws_iam_role" "ecs_task_execution" {
  name = "ecsTaskExecutionRole"
}

############################
# SECURITY GROUPS
############################

resource "aws_security_group" "alb" {
  name   = "alb-sg"
  vpc_id = var.vpc_id
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "ecs_ec2" {
  name   = "ecs-ec2-sg"
  vpc_id = var.vpc_id
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "frontend_task" {
  name   = "frontend-task-sg"
  vpc_id = var.vpc_id
  ingress {
    from_port       = var.frontend_port
    to_port         = var.frontend_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "backend_task" {
  name   = "backend-task-sg"
  vpc_id = var.vpc_id
  ingress {
    from_port       = var.backend_port
    to_port         = var.backend_port
    protocol        = "tcp"
    security_groups = [aws_security_group.frontend_task.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

############################
# ECS CLUSTERS & NAMESPACE
############################

resource "aws_ecs_cluster" "backend"  { name = "backend" }
resource "aws_ecs_cluster" "frontend" { name = "frontend" }

resource "aws_service_discovery_http_namespace" "internal" {
  name        = "internal.local"
  description = "Namespace for ECS Service Connect"
}

############################
# LAUNCH TEMPLATES & ASGs
############################

resource "aws_launch_template" "backend" {
  name_prefix            = "backend-ecs-"
  image_id               = data.aws_ami.ecs.id
  instance_type          = "t3.medium"
  vpc_security_group_ids = [aws_security_group.ecs_ec2.id]
  iam_instance_profile   { name = aws_iam_instance_profile.ecs.name }
  user_data = base64encode("#!/bin/bash\necho \"ECS_CLUSTER=backend\" > /etc/ecs/ecs.config")
}

resource "aws_launch_template" "frontend" {
  name_prefix            = "frontend-ecs-"
  image_id               = data.aws_ami.ecs.id
  instance_type          = "t3.medium"
  vpc_security_group_ids = [aws_security_group.ecs_ec2.id]
  iam_instance_profile   { name = aws_iam_instance_profile.ecs.name }
  user_data = base64encode("#!/bin/bash\necho \"ECS_CLUSTER=frontend\" > /etc/ecs/ecs.config")
}

resource "aws_autoscaling_group" "backend" {
  name_prefix         = "backend-asg-"
  min_size            = 0
  max_size            = 2
  desired_capacity    = 1
  vpc_zone_identifier = var.private_subnets
  launch_template {
    id      = aws_launch_template.backend.id
    version = "$Latest"
  }
}

resource "aws_autoscaling_group" "frontend" {
  name_prefix         = "frontend-asg-"
  min_size            = 0
  max_size            = 2
  desired_capacity    = 1
  vpc_zone_identifier = var.public_subnets
  launch_template {
    id      = aws_launch_template.frontend.id
    version = "$Latest"
  }
}

############################
# CAPACITY PROVIDERS
############################

resource "aws_ecs_capacity_provider" "backend_cp" {
  name = "backend-cp"
  auto_scaling_group_provider {
    auto_scaling_group_arn = aws_autoscaling_group.backend.arn
    managed_scaling {
      status          = "ENABLED"
      target_capacity = 100
    }
  }
}

resource "aws_ecs_capacity_provider" "frontend_cp" {
  name = "frontend-cp"
  auto_scaling_group_provider {
    auto_scaling_group_arn = aws_autoscaling_group.frontend.arn
    managed_scaling {
      status          = "ENABLED"
      target_capacity = 100
    }
  }
}

resource "aws_ecs_cluster_capacity_providers" "backend" {
  cluster_name       = aws_ecs_cluster.backend.name
  capacity_providers = [aws_ecs_capacity_provider.backend_cp.name]
}

resource "aws_ecs_cluster_capacity_providers" "frontend" {
  cluster_name       = aws_ecs_cluster.frontend.name
  capacity_providers = [aws_ecs_capacity_provider.frontend_cp.name]
}

############################
# TASK DEFINITIONS
############################

resource "aws_ecs_task_definition" "backend" {
  family                   = "backend"
  requires_compatibilities = ["EC2"]
  network_mode             = "awsvpc"
  cpu                      = 512
  memory                   = 1024
  execution_role_arn       = data.aws_iam_role.ecs_task_execution.arn

  container_definitions = jsonencode([{
    name  = "backend"
    image = var.backend_image
    portMappings = [{ 
      name          = "backend-port" 
      containerPort = var.backend_port 
      hostPort      = var.backend_port
      protocol      = "tcp"
    }]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = var.backend_log_group
        "awslogs-region"        = var.aws_region
        "awslogs-stream-prefix" = "backend"
      }
    }
  }])
}

resource "aws_ecs_task_definition" "frontend" {
  family                   = "frontend"
  requires_compatibilities = ["EC2"]
  network_mode             = "awsvpc"
  cpu                      = 512
  memory                   = 1024
  execution_role_arn       = data.aws_iam_role.ecs_task_execution.arn

  container_definitions = jsonencode([{
    name  = "frontend"
    image = var.frontend_image
    portMappings = [{ 
      name          = "frontend-port"
      containerPort = var.frontend_port 
      hostPort      = var.frontend_port
      protocol      = "tcp"
    }]
    # logConfiguration = {
    #   logDriver = "awslogs"
    #   options = {
    #     "awslogs-group"         = var.frontend_log_group
    #     "awslogs-region"        = var.aws_region
    #     "awslogs-stream-prefix" = "frontend"
    #   }
    # }
  }])
}

############################
# ECS SERVICES
############################

resource "aws_ecs_service" "backend" {
  name            = "backend-service"
  cluster         = aws_ecs_cluster.backend.id
  task_definition = aws_ecs_task_definition.backend.arn
  desired_count   = 1
  wait_for_steady_state = true

  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200
  force_new_deployment               = true

  capacity_provider_strategy {
    capacity_provider = aws_ecs_capacity_provider.backend_cp.name
    weight = 1
  }

  network_configuration {
    subnets         = var.private_subnets
    security_groups = [aws_security_group.backend_task.id]
  }

  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.internal.arn
    service {
      port_name      = "backend-port"
      discovery_name = "backend"
      client_alias {
        port     = var.backend_port
        dns_name = "backend.internal.local"
      }
    }
  }
  depends_on = [aws_autoscaling_group.backend]
}

resource "aws_ecs_service" "frontend" {
  name            = "frontend-service"
  cluster         = aws_ecs_cluster.frontend.id
  task_definition = aws_ecs_task_definition.frontend.arn
  desired_count   = 1
  depends_on      = [aws_ecs_service.backend, aws_autoscaling_group.frontend]

  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200
  force_new_deployment               = true

  capacity_provider_strategy {
    capacity_provider = aws_ecs_capacity_provider.frontend_cp.name
    weight = 1
  }

  network_configuration {
    subnets         = var.public_subnets
    security_groups = [aws_security_group.frontend_task.id]
  }

  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.internal.arn
  }

  load_balancer {
    target_group_arn = var.frontend_target_group_arn
    container_name   = "frontend"
    container_port   = var.frontend_port
  }
}