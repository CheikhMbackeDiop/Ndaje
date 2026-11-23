output "ecr_repository_url" {
  description = "Adresse du registre ECR de l'API"
  value       = aws_ecr_repository.api.repository_url
}

output "github_actions_role_arn" {
  description = "ARN du rôle utilisé par GitHub Actions, à renseigner dans le workflow"
  value       = aws_iam_role.github_actions.arn
}

output "db_endpoint" {
  description = "Adresse de la base RDS (accessible uniquement depuis le VPC)"
  value       = aws_db_instance.main.address
}

output "db_password_secret_arn" {
  description = "ARN du secret contenant le mot de passe de la base"
  value       = aws_secretsmanager_secret.db_password.arn
}
