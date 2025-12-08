resource "aws_lb" "alb" {
  name               = "ecs-alb"
  load_balancer_type = "application"
  internal           = false
  subnets            = var.public_subnets
}


# Target Group for ECS Service

resource "aws_lb_target_group" "ecs_tg" {
  name     = "ecs-tg"
  port     = var.ecs_tg_port
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  target_type = "ip"
}

# Listener for ALB

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ecs_tg.arn
  }
}
