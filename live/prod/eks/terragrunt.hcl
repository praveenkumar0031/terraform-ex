# live/prod/eks/terragrunt.hcl
include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/eks"
}

inputs = {
  aws_region      = "us-east-1"
  environment     = "prod"
  vpc_cidr        = "10.20.0.0/16"
  public_subnets  = ["10.20.1.0/24", "10.20.2.0/24", "10.20.3.0/24"]
  private_subnets = ["10.20.10.0/24", "10.20.11.0/24", "10.20.12.0/24"]
  
  # Highly available setup: Multi-NAT Gateway & baseline multi-node footprint
  instance_types     = ["t3.micro"]
  capacity_type      = "ON_DEMAND"
  min_size           = 3
  max_size           = 8
  desired_size       = 3
  single_nat_gateway = false
}