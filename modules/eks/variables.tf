variable "aws_region" {
  type        = string
  description = "The AWS region to deploy infrastructure into"
}

variable "environment" {
  type        = string
  description = "Deployment environment name (e.g., dev, prod)"
}

variable "vpc_cidr" {
  type        = string
  description = "The base CIDR block for the VPC"
}

variable "public_subnets" {
  type        = list(string)
  description = "List of public subnet CIDRs"
}

variable "private_subnets" {
  type        = list(string)
  description = "List of private subnet CIDRs"
}

variable "single_nat_gateway" {
  type        = bool
  description = "Should be true if you want to provision a single shared NAT Gateway across all private networks"
}

variable "instance_types" {
  type        = list(string)
  description = "EC2 instance types for the EKS worker nodes"
}

variable "capacity_type" {
  type        = string
  description = "Capacity type for node group (ON_DEMAND or SPOT)"
}

variable "min_size" {
  type        = number
  description = "Minimum number of worker nodes"
}

variable "max_size" {
  type        = number
  description = "Maximum number of worker nodes"
}

variable "desired_size" {
  type        = number
  description = "Desired number of worker nodes"
}