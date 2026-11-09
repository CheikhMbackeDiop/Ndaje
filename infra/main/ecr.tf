# Registre où sont stockées les images Docker de l'API
resource "aws_ecr_repository" "api" {
  name                 = "ndaje-api"
  image_tag_mutability = "IMMUTABLE"

  # Analyse les vulnérabilités à chaque image poussée
  image_scanning_configuration {
    scan_on_push = true
  }
}

# Ne garde que les 10 dernières images, pour limiter les coûts de stockage
resource "aws_ecr_lifecycle_policy" "api" {
  repository = aws_ecr_repository.api.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Garder les 10 dernières images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 10
      }
      action = {
        type = "expire"
      }
    }]
  })
}
