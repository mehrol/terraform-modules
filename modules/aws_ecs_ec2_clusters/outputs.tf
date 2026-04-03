output "clarity_cluster" { value = aws_ecs_cluster.clarity.name }
output "backend_dns"      { value = "backend.internal.local" }
