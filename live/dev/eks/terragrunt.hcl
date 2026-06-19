# live/dev/eks/terragrunt.hcl
include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/eks"
}

inputs = {
  aws_region      = "us-east-1"
  environment     = "dev"
  vpc_cidr        = "10.10.0.0/16"
  public_subnets  = ["10.10.1.0/24", "10.10.2.0/24", "10.10.3.0/24"]
  private_subnets = ["10.10.10.0/24", "10.10.11.0/24", "10.10.12.0/24"]
  
  # Cheap, burstable instances with single NAT gateway to minimize monthly bills
  instance_types     = ["t3.micro"]
  capacity_type      = "ON_DEMAND"
  min_size           = 1
  max_size           = 3
  desired_size       = 1
  single_nat_gateway = true
}