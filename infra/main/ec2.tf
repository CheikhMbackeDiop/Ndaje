# Mot de passe de la base, généré par Terraform
resource "random_password" "db" {
  length           = 32
  special          = true
  override_special = "!#$%^&*()-_=+[]{}<>:?"
}

# Rangé dans SSM Parameter Store (chiffré, gratuit), lu par le serveur au déploiement
resource "aws_ssm_parameter" "db_password" {
  name  = "/ndaje/db-password"
  type  = "SecureString"
  value = random_password.db.result
}

# Dernière image Amazon Linux 2023, publiée par AWS dans SSM
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Rôle du serveur
data "aws_iam_policy_document" "ec2_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "server" {
  name               = "ndaje-server"
  assume_role_policy = data.aws_iam_policy_document.ec2_trust.json
}

# Pilotage par SSM (commandes à distance, session sans clé SSH)
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.server.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Lecture des images dans ECR
resource "aws_iam_role_policy_attachment" "ecr_read" {
  role       = aws_iam_role.server.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# Lecture du mot de passe de la base
data "aws_iam_policy_document" "server_params" {
  statement {
    actions   = ["ssm:GetParameter"]
    resources = [aws_ssm_parameter.db_password.arn]
  }

  statement {
    actions   = ["kms:Decrypt"]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["ssm.${var.region}.amazonaws.com"]
    }
  }
}

resource "aws_iam_role_policy" "server_params" {
  name   = "read-db-password"
  role   = aws_iam_role.server.id
  policy = data.aws_iam_policy_document.server_params.json
}

resource "aws_iam_instance_profile" "server" {
  name = "ndaje-server"
  role = aws_iam_role.server.name
}

# Serveur : l'API et PostgreSQL tournent en conteneurs (check user-data.sh.tftpl)
resource "aws_instance" "api" {
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = "t3.micro"
  availability_zone      = "${var.region}a"
  vpc_security_group_ids = [aws_security_group.api.id]
  iam_instance_profile   = aws_iam_instance_profile.server.name

  root_block_device {
    volume_size = 10
    volume_type = "gp3"
    encrypted   = true
  }

  # Accès aux métadonnées uniquement avec jeton (IMDSv2)
  metadata_options {
    http_tokens = "required"
  }

  user_data = templatefile("${path.module}/user-data.sh.tftpl", {
    region   = var.region
    registry = split("/", aws_ecr_repository.api.repository_url)[0]
  })
  user_data_replace_on_change = true

  # Une nouvelle image Amazon Linux ne doit pas recréer le serveur
  lifecycle {
    ignore_changes = [ami]
  }

  tags = {
    Name = "ndaje-server"
  }
}
