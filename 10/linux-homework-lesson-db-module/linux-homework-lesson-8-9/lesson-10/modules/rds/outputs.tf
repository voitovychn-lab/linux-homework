output "db_endpoint" {
  description = "Database endpoint for RDS or Aurora"
  value = var.use_aurora ? (
    aws_rds_cluster.aurora[0].endpoint
    ) : (
    aws_db_instance.standard[0].address
  )
}

output "db_port" {
  description = "Database connection port"
  value = var.use_aurora ? (
    aws_rds_cluster.aurora[0].port
    ) : (
    aws_db_instance.standard[0].port
  )
}

output "db_identifier" {
  description = "RDS instance or Aurora cluster identifier"
  value = var.use_aurora ? (
    aws_rds_cluster.aurora[0].id
    ) : (
    aws_db_instance.standard[0].identifier
  )
}

output "security_group_id" {
  description = "Database security group ID"
  value       = aws_security_group.rds.id
}

output "subnet_group_name" {
  description = "Database subnet group name"
  value       = aws_db_subnet_group.default.name
}

output "aurora_reader_endpoint" {
  description = "Aurora reader endpoint"
  value = var.use_aurora ? (
    aws_rds_cluster.aurora[0].reader_endpoint
  ) : null
}