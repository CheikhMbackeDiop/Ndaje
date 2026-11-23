locals {
  db_name     = "ndaje"
  db_username = "ndaje"
}

# Mot de passe généré par Terraform (caractères refusés par RDS exclus)
resource "random_password" "db" {
  length           = 32
  special          = true
  override_special = "!#$%^&*()-_=+[]{}<>:?"
}

# Mot de passe de la base, lu par App Runner au démarrage de l'API
resource "aws_secretsmanager_secret" "db_password" {
  name                    = "ndaje/db-password"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = random_password.db.result
}

# Sous-réseaux dans lesquels RDS peut placer la base
resource "aws_db_subnet_group" "main" {
  name       = "ndaje-db"
  subnet_ids = data.aws_subnets.default.ids
}

# Base PostgreSQL 17
resource "aws_db_instance" "main" {
  identifier     = "ndaje-db"
  engine         = "postgres"
  engine_version = "17"
  instance_class = "db.t4g.micro"

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = local.db_name
  username = local.db_username
  password = random_password.db.result

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false
  multi_az               = false

  backup_retention_period    = 7
  auto_minor_version_upgrade = true

  #suppression possible sans snapshot final
  deletion_protection = false
  skip_final_snapshot = true
}
