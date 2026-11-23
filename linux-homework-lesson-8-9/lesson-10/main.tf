
provider "aws" {
  region = "us-west-2"
}

# Використання VPC з домашнього завдання №5
data "terraform_remote_state" "lesson5" {
  backend = "s3"

  config = {
    bucket = "nazar-voitovych-terraform-state-lesson-5"
    key    = "lesson-5/terraform.tfstate"
    region = "us-west-2"
  }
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

  # Використовуємо приватні підмережі з ДЗ №5
  subnet_ids = data.terraform_remote_state.lesson5.outputs.private_subnets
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

  # AWS Secrets Manager generates and manages the password
  manage_master_user_password = true

  vpc_id = data.terraform_remote_state.lesson5.outputs.vpc_id

  subnet_private_ids = data.terraform_remote_state.lesson5.outputs.private_subnets
  subnet_public_ids  = data.terraform_remote_state.lesson5.outputs.public_subnets

  publicly_accessible = false
  allowed_cidr_blocks = []

  multi_az                = false
  backup_retention_period = 7

  tags = {
    Environment = "dev"
    Project     = "lesson-db-module"
  }
}
