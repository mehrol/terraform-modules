output "frontend_cluster" { value = aws_ecs_cluster.frontend.name }
output "backend_cluster"  { value = aws_ecs_cluster.backend.name }
output "backend_dns"      { value = "backend.internal.local" }
