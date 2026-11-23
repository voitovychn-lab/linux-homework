# ECR — адреса Docker-репозиторію
output "ecr_repository_url" {
  description = "URL репозиторію Django в ECR"
  value       = module.ecr.repository_url
}

# EKS — назва Kubernetes-кластера
output "eks_cluster_name" {
  description = "Назва EKS кластера"
  value       = module.eks.cluster_name
}

# EKS — адреса Kubernetes API
output "eks_cluster_endpoint" {
  description = "Endpoint EKS кластера"
  value       = module.eks.cluster_endpoint
}

# EKS — група робочих вузлів
output "eks_node_group_name" {
  description = "Назва Node Group"
  value       = module.eks.node_group_name
}

# VPC — ID підмереж із ДЗ №5
output "private_subnets" {
  description = "Приватні підмережі з попереднього завдання"
  value       = data.terraform_remote_state.lesson5.outputs.private_subnets
}

# RDS / Aurora — адреса бази даних
output "db_endpoint" {
  description = "Endpoint RDS або Aurora"
  value       = module.rds.db_endpoint
}

# RDS / Aurora — порт підключення
output "db_port" {
  description = "Порт бази даних"
  value       = module.rds.db_port
}

# RDS / Aurora — ідентифікатор
output "db_identifier" {
  description = "Ідентифікатор RDS або Aurora"
  value       = module.rds.db_identifier
}

# RDS / Aurora — Security Group
output "db_security_group_id" {
  description = "ID Security Group бази даних"
  value       = module.rds.security_group_id
}

# RDS / Aurora — Subnet Group
output "db_subnet_group_name" {
  description = "Назва DB Subnet Group"
  value       = module.rds.subnet_group_name
}

# Aurora — адреса для читання
output "aurora_reader_endpoint" {
  description = "Reader endpoint Aurora"
  value       = module.rds.aurora_reader_endpoint
}
