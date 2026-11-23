
variable "name" {
  description = "Name of the database instance or cluster"
  type        = string
  default     = "myapp-db"
}

variable "use_aurora" {
  description = "Create Aurora instead of standard RDS"
  type        = bool
  default     = false
}

variable "engine" {
  description = "RDS database engine: postgres or mysql"
  type        = string
  default     = "postgres"
}

variable "engine_version" {
  description = "RDS engine version"
  type        = string
  default     = "17.2"
}

variable "engine_cluster" {
  description = "Aurora database engine"
  type        = string
  default     = "aurora-postgresql"
}

variable "engine_version_cluster" {
  description = "Aurora engine version"
  type        = string
  default     = "15.3"
}

variable "instance_class" {
  description = "Database instance class"
  type        = string
  default     = "db.t3.medium"
}

variable "aurora_instance_count" {
  description = "Number of Aurora instances"
  type        = number
  default     = 1
}

variable "allocated_storage" {
  description = "RDS storage size in GB"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Initial database name"
  type        = string
  default     = "myapp"
}

variable "username" {
  description = "Master database username"
  type        = string
  default     = "dbadmin"
}

variable "password" {
  description = "Master database password (only when Secrets Manager is disabled)"
  type        = string
  sensitive   = true
  default     = null
}

variable "manage_master_user_password" {
  description = "Let AWS Secrets Manager manage the database password"
  type        = bool
  default     = true
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "subnet_private_ids" {
  description = "Private subnet IDs"
  type        = list(string)
}

variable "subnet_public_ids" {
  description = "Public subnet IDs"
  type        = list(string)
  default     = []
}

variable "publicly_accessible" {
  description = "Enable public database access"
  type        = bool
  default     = false
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to access the database"
  type        = list(string)
  default     = []
}

variable "multi_az" {
  description = "Enable Multi-AZ for standard RDS"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Backup retention period in days"
  type        = number
  default     = 7
}

variable "parameter_group_family_rds" {
  description = "RDS parameter group family"
  type        = string
  default     = "postgres17"
}

variable "parameter_group_family_aurora" {
  description = "Aurora parameter group family"
  type        = string
  default     = "aurora-postgresql15"
}

variable "parameters" {
  description = "Custom database parameters"
  type        = map(string)
  default = {
    max_connections = "200"
    log_statement   = "ddl"
    work_mem        = "4096"
  }
}

variable "tags" {
  description = "AWS resource tags"
  type        = map(string)
  default     = {}
}
