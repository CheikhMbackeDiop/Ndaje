output "ecr_repository_url" {
  description = "Adresse du registre ECR de l'API"
  value       = aws_ecr_repository.api.repository_url
}

output "github_actions_role_arn" {
  description = "ARN du rôle utilisé par GitHub Actions, à renseigner dans le workflow"
  value       = aws_iam_role.github_actions.arn
}

output "server_instance_id" {
  description = "Identifiant du serveur, utilisé par SSM"
  value       = aws_instance.api.id
}

output "server_public_ip" {
  description = "Adresse publique du serveur (change à chaque redémarrage)"
  value       = aws_instance.api.public_ip
}
