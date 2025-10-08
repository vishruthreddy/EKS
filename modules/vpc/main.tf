# -------------------------
# Variables
# -------------------------
variable "create_vpc" {
  type        = bool
  description = "Whether to create a new VPC"
}

variable "cluster_name" {
  type        = string
  description = "Name of the cluster for tagging resources"
}

variable "vpc_id" {
  description = "ID of the existing VPC to use if creation fails or not desired"
  type        = string
  default     = ""
}

variable "subnet_ids" {
  description = "List of existing subnet IDs if not creating new subnets"
  type        = list(string)
  default     = []
}

variable "cidr_block" {
  type        = string
  description = "CIDR block for the new VPC"
  default     = "10.0.0.0/16"
}

variable "azs" {
  type        = list(string)
  description = "Availability zones for new subnets"
  default     = []
}

# -------------------------
# Attempt to create VPC
# -------------------------
resource "aws_vpc" "this" {
  count      = var.create_vpc && var.vpc_id == "" ? 1 : 0
  cidr_block = var.cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "tf-${var.cluster_name}-vpc"
  }
}

# -------------------------
# Attempt to create Subnets
# -------------------------
resource "aws_subnet" "this" {
  count             = var.create_vpc && length(var.subnet_ids) == 0 ? length(var.azs) : 0
  vpc_id            = aws_vpc.this[0].id
  cidr_block        = cidrsubnet(var.cidr_block, 8, count.index)
  availability_zone = var.azs[count.index]

  tags = {
    Name = "tf-${var.cluster_name}-subnet-${count.index}"
  }
}

# -------------------------
# Local values for fallback
# -------------------------
locals {
  # If VPC was created, use it; otherwise use provided vpc_id
  effective_vpc_id = length(aws_vpc.this) > 0 ? aws_vpc.this[0].id : var.vpc_id

  # If subnets were created, use them; otherwise use provided subnet_ids
  effective_subnet_ids = length(aws_subnet.this) > 0 ? aws_subnet.this[*].id : var.subnet_ids
}

# -------------------------
# Outputs
# -------------------------
output "vpc_id" {
  value = local.effective_vpc_id
}

output "subnet_ids" {
  value = local.effective_subnet_ids
}

output "subnet_types" {
  value = { for s in local.effective_subnet_ids : s => "public" }
}

