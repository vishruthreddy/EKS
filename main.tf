# -------------------------
# Provider
# -------------------------
provider "aws" {
  region = var.region
}

# -------------------------
# VPC Module
# -------------------------
module "vpc" {
  source      = "./modules/vpc"
   
  cluster_name = var.cluster_name
  create_vpc   = var.create_vpc
  vpc_id       = var.vpc_id
  subnet_ids   = var.subnet_ids
  cidr_block   = var.cidr_block
  azs          = var.azs
}

# -------------------------
# IAM Module
# -------------------------
module "iam" {
  source = "./modules/iam"

  create_iam_roles = var.create_iam_roles
  cluster_role_arn = var.cluster_role_arn
  node_role_arn    = var.node_role_arn
}

# -------------------------
# EKS Module
# -------------------------
module "eks" {
  source           = "./modules/eks"

  cluster_name     = var.cluster_name
  region           = var.region
  vpc_id           = module.vpc.vpc_id
  subnet_ids       = module.vpc.subnet_ids
  cluster_role_arn = module.iam.cluster_role_arn
  node_role_arn    = module.iam.node_role_arn
}

# -------------------------
# Outputs
# -------------------------
output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "eks_cluster_oidc" {
  value = module.eks.cluster_oidc
}

# -------------------------
# Variables
# -------------------------
variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-2"
}


variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "my-eks-cluster1"
}

# VPC variables
variable "create_vpc" {
  description = "Whether to create a new VPC"
  type        = bool
  default     = true
}

variable "vpc_id" {
  description = "Existing VPC ID (if create_vpc = false)"
  type        = string
  default     = "vpc-5a863f32"
}

variable "subnet_ids" {
  description = "Existing subnet IDs to use if create_vpc = false"
  type        = list(string)
  default     = ["subnet-e6932a8e", "subnet-3145b44b"]
}

variable "cidr_block" {
  description = "CIDR block for new VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "Availability zones for new subnets"
  type        = list(string)
  default     = ["us-east-2a", "us-east-2b"]
}

# IAM variables
variable "create_iam_roles" {
  description = "Whether to create IAM roles"
  type        = bool
  default     = true
}

variable "cluster_role_arn" {
  description = "Existing IAM role ARN for EKS cluster"
  type        = string
  default     = ""
}

variable "node_role_arn" {
  description = "Existing IAM role ARN for EKS nodes"
  type        = string
  default     = ""
}

