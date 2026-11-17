resource "aws_ecr_repository" "app" {
  name                 = var.proyecto
  image_tag_mutability = "MUTABLE"
  force_delete         = true # permite terraform destroy aunque tenga imágenes

  image_scanning_configuration {
    scan_on_push = true
  }
}

# Guarda solo las últimas 10 imágenes
resource "aws_ecr_lifecycle_policy" "app" {
  repository = aws_ecr_repository.app.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Mantener las ultimas 10 imagenes"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 10
      }
      action = { type = "expire" }
    }]
  })
}
