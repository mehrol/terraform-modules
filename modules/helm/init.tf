resource "helm_release" "release" {
  name              = var.name
  chart             = var.chart
  repository        = "../helm"
  namespace         = var.namespace

  values = [
    file("../helm/${var.chart}/${var.value}.yaml")
  ]
  
  create_namespace  = true
  cleanup_on_fail   = true
  dependency_update = true
  force_update      = true
  timeout           = 600
}
