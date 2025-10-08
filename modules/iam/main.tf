resource "aws_iam_role" "cluster_role" {
  count = var.create_iam_roles ? 1 : 0
  name  = "myeksClusterRole"

  assume_role_policy = data.aws_iam_policy_document.eks_cluster_assume.json
}

data "aws_iam_policy_document" "eks_cluster_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "node_role" {
  count = var.create_iam_roles ? 1 : 0
  name  = "EKSnodegrouprole"

  assume_role_policy = data.aws_iam_policy_document.eks_node_assume.json
}

data "aws_iam_policy_document" "eks_node_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# ---------------------
# Attach Managed Policies
# ---------------------

# Cluster Role Policies
resource "aws_iam_role_policy_attachment" "cluster_policy" {
  count      = var.create_iam_roles ? 1 : 0
  role       = aws_iam_role.cluster_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_iam_role_policy_attachment" "service_policy" {
  count      = var.create_iam_roles ? 1 : 0
  role       = aws_iam_role.cluster_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSServicePolicy"
}

# Node Role Policies
resource "aws_iam_role_policy_attachment" "node_worker_policy" {
  count      = var.create_iam_roles ? 1 : 0
  role       = aws_iam_role.node_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "node_registry_policy" {
  count      = var.create_iam_roles ? 1 : 0
  role       = aws_iam_role.node_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy_attachment" "node_cni_policy" {
  count      = var.create_iam_roles ? 1 : 0
  role       = aws_iam_role.node_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

# ---------------------
# Outputs
# ---------------------
output "cluster_role_arn" {
  value = var.create_iam_roles ? aws_iam_role.cluster_role[0].arn : var.cluster_role_arn
}

output "node_role_arn" {
  value = var.create_iam_roles ? aws_iam_role.node_role[0].arn : var.node_role_arn
}
variable "create_iam_roles" { type = bool }
variable "cluster_role_arn" { type = string }
variable "node_role_arn" { type = string }