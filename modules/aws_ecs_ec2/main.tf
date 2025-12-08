# ECS Cluster
resource "aws_ecs_cluster" "main" {
  name = var.cluster_name
}

# Multi-Container Task Definition (LOCALHOST communication)
resource "aws_ecs_task_definition" "multi" {
  family                   = var.task_family
  network_mode             = "bridge"          # <-- EC2-friendly, localhost OK
  requires_compatibilities = ["EC2"]           # <-- changed from FARGATE

  cpu    = "256"   # optional for EC2, can tune
  memory = "512"   # optional for EC2

  container_definitions = jsonencode([
    {
      name      = "app1"
      image     = "nginx:latest"
      essential = true
      portMappings = [{
        containerPort = 8080
        hostPort      = 8080      # ALB will hit EC2 instance on this port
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

# ECS Service on EC2
resource "aws_ecs_service" "service" {
  name            = "multi-container-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.multi.arn
  launch_type     = "EC2"         # <-- changed from FARGATE
  desired_count   = 1

  # ❗ For EC2 + bridge mode, do NOT use network_configuration (that is only for awsvpc)
  # Networking is controlled by the EC2 instance's subnet + security group

  # If you are wiring to an ALB target group, add:
  # load_balancer {
  #   target_group_arn = aws_lb_target_group.ecs_tg.arn
  #   container_name   = "app1"
  #   container_port   = 8080
  # }

  deployment_minimum_healthy_percent = 50
  deployment_maximum_percent         = 200
}
