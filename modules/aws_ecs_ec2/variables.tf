variable "cluster_name" {
    type = string
    default = "nginix-ecs-cluster"
}
variable "task_family" {
    type = string
    default = "nginix-ecs-task-family"
}
variable "public_subnets" {}
variable "private_subnets" {}
