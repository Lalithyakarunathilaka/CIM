terraform {
  required_version = ">= 1.0.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# VPC and Networking
module "vpc" {
  source = "terraform-aws-modules/vpc/aws"
  name   = "cloudmart-vpc"
  cidr   = "10.0.0.0/16"

  azs             = ["${var.aws_region}a", "${var.aws_region}b"]
  private_subnets  = ["10.0.1.0/24", "10.0.2.0/24"]
  public_subnets   = ["10.0.101.0/24", "10.0.102.0/24"]
  database_subnets = ["10.0.201.0/24", "10.0.202.0/24"]

  create_database_subnet_group = true
  enable_nat_gateway = true
  single_nat_gateway = true

  tags = {
    Project     = "cloudmart"
    Environment = "prod"
    Team        = "group-01"
    Owner       = "admin@cloudmart.example"
  }
}

# EKS Cluster
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 19.0"

  cluster_name    = "cloudmart-cluster"
  cluster_version = "1.27"

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  eks_managed_node_groups = {
    general = {
      desired_size = 2
      min_size     = 2
      max_size     = 5

      instance_types = ["t3.medium"]
      capacity_type  = "ON_DEMAND"
    }
  }

  tags = {
    Project     = "cloudmart"
    Environment = "prod"
    Team        = "group-01"
    Owner       = "admin@cloudmart.example"
  }
}

# DynamoDB for Product Service
resource "aws_dynamodb_table" "products" {
  name           = "cloudmart-products"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "id"

  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Project     = "cloudmart"
    Environment = "prod"
    Team        = "group-01"
    Owner       = "admin@cloudmart.example"
  }
}

# RDS for User Service
resource "aws_db_instance" "users" {
  identifier           = "cloudmart-users"
  engine               = "postgres"
  engine_version       = "15"
  instance_class       = "db.t3.micro"
  allocated_storage    = 20
  db_name              = "cloudmart_users"
  username             = "cloudmart_admin"
  password             = var.db_password
  skip_final_snapshot  = true
  backup_retention_period = 7
  vpc_security_group_ids = [aws_security_group.rds.id]
  db_subnet_group_name   = module.vpc.database_subnet_group_name

  tags = {
    Project     = "cloudmart"
    Environment = "prod"
    Team        = "group-01"
    Owner       = "admin@cloudmart.example"
  }
}

resource "aws_security_group" "rds" {
  name        = "cloudmart-rds-sg"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [module.eks.node_security_group_id]
  }

  tags = {
    Project     = "cloudmart"
    Environment = "prod"
    Team        = "group-01"
    Owner       = "admin@cloudmart.example"
  }
}

# SQS for Orders
resource "aws_sqs_queue" "orders" {
  name                      = "cloudmart-orders"
  message_retention_seconds = 86400

  tags = {
    Project     = "cloudmart"
    Environment = "prod"
    Team        = "group-01"
    Owner       = "admin@cloudmart.example"
  }
}
