# ECS Cluster

resource "aws_ecs_cluster" "main" {
  name = var.cluster_name
}

# Multi-Container Task Definition (LOCALHOST communication)
resource "aws_ecs_task_definition" "multi" {
  family                   = var.task_family
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"

  container_definitions = jsonencode([
    {
      name      = "app1"
      image     = "nginx:latest"
      essential = true
      portMappings = [{
        containerPort = 8080
        hostPort      = 8080
      }]
    },
    {
      name      = "app2"
      image     = "busybox"
      essential = true
      command   = ["sh", "-c", "while true; do echo hello from app2; sleep 5; done"]
    }
  ])
}

# ECS Service

resource "aws_ecs_service" "service" {
  name            = "multi-container-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.multi.arn
  launch_type     = "FARGATE"
  desired_count   = 1

  network_configuration {
    subnets         = var.private_subnets
    assign_public_ip = false
    security_groups  = []
  }
}



