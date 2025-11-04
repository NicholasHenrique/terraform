module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0" # Specify a stable version

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets # Best practice to run nodes in private subnets

  cluster_endpoint_public_access  = true  # Enables public access to the endpoint
  cluster_endpoint_private_access = true  # Keeps private access enabled (as per your current configuration)
  cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"] # Allows access from any IP address. See the security note below!

  # Explicitly define an Access Entry for the IAM identity that runs Terraform.
  access_entries = {
    TerraformProvisionerAdmin = { // Give this Access Entry a logical name.
      principal_arn = data.aws_caller_identity.current.arn # Uses the ARN of the identity running Terraform
      policy_associations = {
        EKSClusterAdminPolicy = { // Name of the political association
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }
      # Alternatively, instead of policy_associations, you could use kubernetes_groups:
      # kubernetes_groups = ["system:masters"]
      # Note: Check the module documentation for the best way to assign admin permissions via access_entries
      # The AmazonEKSClusterAdminPolicy association is generally the recommended method.
    }
    # You can add additional Access Entries here for other users or roles if needed.
  }

  eks_managed_node_group_defaults = {
    ami_type = "AL2_x86_64" # Amazon Linux 2
  }

  eks_managed_node_groups = {
    main_nodes = {
      name           = "${var.cluster_name}-main-nodes"
      instance_types = var.node_instance_types
      min_size       = var.node_group_min_size
      max_size       = var.node_group_max_size
      desired_size   = var.node_group_desired_size

      iam_role_name = "${var.cluster_name}-main-ng-role"

      # You can add more configurations here, like disk_size, labels, taints, etc.
      # disk_size      = 50
      # labels = {
      #   "role" = "application"
      # }
    }
  }

  # Cluster security group
  # cluster_security_group_additional_rules = {
  #   allow_all_ingress_from_vpc = {
  #     type        = "ingress"
  #     from_port   = 0
  #     to_port     = 0
  #     protocol    = "-1"
  #     cidr_blocks = [module.vpc.vpc_cidr_block]
  #     description = "Allow all traffic from within the VPC"
  #   }
  # }

  # Node security group
  # node_security_group_additional_rules = {
  #   allow_all_ingress_from_vpc = {
  #     type        = "ingress"
  #     from_port   = 0
  #     to_port     = 0
  #     protocol    = "-1"
  #     cidr_blocks = [module.vpc.vpc_cidr_block]
  #     description = "Allow all traffic from within the VPC"
  #   }
  # }

  tags = {
    "Terraform"   = "true"
    "Environment" = var.environment
  }
}