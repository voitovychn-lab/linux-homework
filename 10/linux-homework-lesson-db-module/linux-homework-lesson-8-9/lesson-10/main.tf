provider "aws" {
  region = "us-west-2"
}

# VPC
module "vpc" {
  source = "./modules/vpc"

  vpc_name           = "final-project-vpc"
  vpc_cidr_block     = "10.0.0.0/16"
  public_subnets     = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnets    = ["10.0.3.0/24", "10.0.4.0/24"]
  availability_zones = ["us-west-2a", "us-west-2b"]
}

# Репозиторій Docker-образів
module "ecr" {
  source = "./modules/ecr"

  ecr_name     = "lesson-7-ecr"
  scan_on_push = true
}

# Kubernetes EKS
module "eks" {
  source = "./modules/eks"

  cluster_name = "lesson-7-eks"

  # Використовуємо приватні підмережі VPC
  subnet_ids = module.vpc.private_subnets
}

# Jenkins
module "jenkins" {
  source = "./modules/jenkins"

  cluster_name      = module.eks.cluster_name
  oidc_provider_arn = module.eks.oidc_provider_arn
  oidc_provider_url = module.eks.oidc_provider_url
}

data "aws_eks_cluster_auth" "main" {
  name = module.eks.cluster_name
}

provider "helm" {
  kubernetes {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority)
    token                  = data.aws_eks_cluster_auth.main.token
  }
}

# Argo CD
module "argo_cd" {
  source = "./modules/argo_cd"

  git_repo_url = "https://github.com/voitovychn-lab/linux-homework.git"
}

provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority)
  token                  = data.aws_eks_cluster_auth.main.token
}

# RDS / Aurora Database
module "rds" {
  source = "./modules/rds"

  name       = "lesson-7-db"
  use_aurora = false

  engine                     = "postgres"
  engine_version             = "17.2"
  parameter_group_family_rds = "postgres17"

  instance_class    = "db.t3.medium"
  allocated_storage = 20

  db_name  = "myapp"
  username = "dbadmin"

  # AWS Secrets Manager
  manage_master_user_password = true

  vpc_id = module.vpc.vpc_id

  subnet_private_ids = module.vpc.private_subnets
  subnet_public_ids  = module.vpc.public_subnets

  publicly_accessible = false
  allowed_cidr_blocks = ["10.0.3.0/24", "10.0.4.0/24"]

  multi_az                = false
  backup_retention_period = 7

  tags = {
    Environment = "dev"
    Project     = "final-project"
  }
}
# Prometheus та Grafana
module "monitoring" {
  source = "./modules/monitoring"

  depends_on = [module.eks]
}