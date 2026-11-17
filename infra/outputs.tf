output "url_app" {
  description = "URL pública de la aplicación (dominio externo)"
  value       = "${var.usar_https ? "https" : "http"}://${local.fqdn}"
}

output "alb_dns" {
  description = "DNS del Application Load Balancer"
  value       = aws_lb.app.dns_name
}

output "ecr_repositorio" {
  value = aws_ecr_repository.app.repository_url
}

output "cluster_ecs" {
  value = aws_ecs_cluster.principal.name
}

output "servicio_ecs" {
  value = aws_ecs_service.app.name
}

output "pipeline" {
  value = aws_codepipeline.app.name
}
