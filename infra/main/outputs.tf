output "ecr_repository_url" {
  description = "Adresse du registre ECR de l'API"
  value       = aws_ecr_repository.api.repository_url
}
