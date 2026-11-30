# Réseau par défaut du compte (VPC créé par AWS dans chaque région)
data "aws_vpc" "default" {
  default = true
}

# Pare-feu du serveur : seul le port de l'API est ouvert, pas de port 22 (accès par SSM)
resource "aws_security_group" "api" {
  name        = "ndaje-api"
  description = "Acces HTTP a l API sur le port 8080"
  vpc_id      = data.aws_vpc.default.id
}

resource "aws_vpc_security_group_ingress_rule" "api_http" {
  security_group_id = aws_security_group.api.id
  ip_protocol       = "tcp"
  from_port         = 8080
  to_port           = 8080
  cidr_ipv4         = "0.0.0.0/0"
}

# Sortie libre : téléchargement des images, accès à ECR et SSM
resource "aws_vpc_security_group_egress_rule" "api_all" {
  security_group_id = aws_security_group.api.id
  ip_protocol       = "-1"  # tous les protocoles
  cidr_ipv4         = "0.0.0.0/0"
}
