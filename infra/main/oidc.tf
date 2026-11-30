
# Fournisseur OIDC : AWS accepte les jetons émis par GitHub Actions
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}
locals {
  # Dépôt et branche autorisés à utiliser le rôle (avec les identifiants GitHub du compte et du dépôt)
  github_repo   = "CheikhMbackeDiop@126367706/Ndaje@1433839616"
  github_branch = "main"
}
# Politique de confiance : qui peut utiliser le rôle
data "aws_iam_policy_document" "github_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    # Jeton destiné à AWS
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # Jeton émis pour ce dépôt et cette branche uniquement
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${local.github_repo}:ref:refs/heads/${local.github_branch}"]
    }
  }
}

# Rôle utilisé par le pipeline, sans clé d'accès stockée dans GitHub
resource "aws_iam_role" "github_actions" {
  name               = "ndaje-github-actions"
  assume_role_policy = data.aws_iam_policy_document.github_trust.json
}

# Droits du rôle : envoi d'images dans le registre ndaje-api
data "aws_iam_policy_document" "ecr_push" {
  # Connexion à ECR (cette action ne peut pas être limitée à un registre)
  statement {
    sid       = "EcrLogin"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  # Envoi et lecture des images, limités au registre ndaje-api
  statement {
    sid = "EcrPush"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
      "ecr:DescribeImages",
    ]
    resources = [aws_ecr_repository.api.arn]
  }
}

# Rattachement des droits au rôle
resource "aws_iam_role_policy" "ecr_push" {
  name   = "ecr-push"
  role   = aws_iam_role.github_actions.id
  policy = data.aws_iam_policy_document.ecr_push.json
}

# Droits de déploiement : lancer deploy.sh sur le serveur via SSM, puis suivre le résultat
data "aws_iam_policy_document" "deploy" {
  # Envoi de la commande, limité au serveur ndaje et au document AWS-RunShellScript
  statement {
    sid     = "SsmSendCommand"
    actions = ["ssm:SendCommand"]
    resources = [
      aws_instance.api.arn,
      "arn:aws:ssm:${var.region}::document/AWS-RunShellScript",
    ]
  }

  # Suivi de la commande et lecture de l'état du serveur (actions non limitables à une ressource)
  statement {
    sid = "SsmAndEc2Read"
    actions = [
      "ssm:GetCommandInvocation",
      "ec2:DescribeInstances",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "deploy" {
  name   = "deploy"
  role   = aws_iam_role.github_actions.id
  policy = data.aws_iam_policy_document.deploy.json
}
