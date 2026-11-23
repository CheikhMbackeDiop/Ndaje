# Réseau par défaut du compte (VPC et sous-réseaux créés par AWS dans chaque région)
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Pare-feu de l'API, autorisé par la base à se connecter sur le port 5432
resource "aws_security_group" "api" {
  name        = "ndaje-api"
  description = "Trafic sortant de l API vers la base"
  vpc_id      = data.aws_vpc.default.id
}

resource "aws_vpc_security_group_egress_rule" "api_all" {
  security_group_id = aws_security_group.api.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# Groupe de sécurité de la base : seul le groupe de l'API peut s'y connecter
resource "aws_security_group" "db" {
  name        = "ndaje-db"
  description = "Acces PostgreSQL depuis l API uniquement"
  vpc_id      = data.aws_vpc.default.id
}

resource "aws_vpc_security_group_ingress_rule" "db_from_api" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.api.id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}
