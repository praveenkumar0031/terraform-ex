terraform {
  required_version = ">= 1.5.0"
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

# Data source to fetch available availability zones dynamically
data "aws_availability_zones" "available" {
  state = "available"
}

# 1. VPC Isolation Configuration
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = "${var.environment}-eks-vpc"
  cidr = var.vpc_cidr

  # Grab the first 3 active AZs for high availability
  azs             = slice(data.aws_availability_zones.available.names, 0, 3)
  private_subnets = var.private_subnets
  public_subnets  = var.public_subnets

  enable_nat_gateway     = true
  single_nat_gateway     = var.single_nat_gateway
  one_nat_gateway_per_az = !var.single_nat_gateway

  public_subnet_tags = {
    "kubernetes.io/role/elb" = "1"
  }
  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = "1"
    "k8s.io/cluster-autoscaler/enabled" = "true"
  }
}

# 2. Production EKS Cluster Engine
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = "${var.environment}-platform-cluster"
  cluster_version = "1.34"

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  cluster_endpoint_public_access = true

  # Grant cluster admin permissions to the creator identity (essential for bootstrapping modules)
  enable_cluster_creator_admin_permissions = true

  # 3. AWS Managed Node Groups
  eks_managed_node_groups = {
    workers = {
      min_size     = var.min_size
      max_size     = var.max_size
      desired_size = var.desired_size

      instance_types = var.instance_types
      capacity_type  = var.capacity_type

      # Labels and tags essential for Cluster Autoscaler tracking
      labels = {
        Environment = var.environment
      }

      tags = {
        "k8s.io/cluster-autoscaler/enabled" = "true"
        "k8s.io/cluster-autoscaler/${var.environment}-platform-cluster" = "owned"
      }
    }
  }
}