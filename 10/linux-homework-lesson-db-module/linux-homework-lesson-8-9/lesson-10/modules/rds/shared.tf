# Subnet Group for RDS and Aurora
resource "aws_db_subnet_group" "default" {
  name = "${var.name}-subnet-group"

  subnet_ids = var.publicly_accessible ? var.subnet_public_ids : var.subnet_private_ids

  tags = var.tags
}

# Security Group for RDS and Aurora
resource "aws_security_group" "rds" {
  name        = "${var.name}-sg"
  description = "Security group for RDS and Aurora"
  vpc_id      = var.vpc_id

  tags = var.tags
}

# Allow database connections from trusted networks
resource "aws_vpc_security_group_ingress_rule" "database" {
  for_each = toset(var.allowed_cidr_blocks)

  security_group_id = aws_security_group.rds.id

  cidr_ipv4 = each.value

  from_port = var.use_aurora ? (
    var.engine_cluster == "aurora-mysql" ? 3306 : 5432
    ) : (
    var.engine == "mysql" ? 3306 : 5432
  )

  to_port = var.use_aurora ? (
    var.engine_cluster == "aurora-mysql" ? 3306 : 5432
    ) : (
    var.engine == "mysql" ? 3306 : 5432
  )

  ip_protocol = "tcp"
}

# Outbound traffic
resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.rds.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}