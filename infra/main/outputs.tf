output "ecr_repository_url" {
  description = "Adresse du registre ECR de l'API"
  value       = aws_ecr_repository.api.repository_url
}

output "github_actions_role_arn" {
  description = "ARN du rôle utilisé par GitHub Actions, à renseigner dans le workflow"
  value       = aws_iam_role.github_actions.arn
}
