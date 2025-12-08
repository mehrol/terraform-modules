output "alb_dns" {
  value = aws_lb.alb.dns_name
}

output "target_group_arn" {
  value = aws_lb_target_group.ecs_tg.arn
}
output "listener_arn" {
  value = aws_lb_listener.http.arn
}