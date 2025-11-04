terraform {
  required_version = ">= 1.11.4" # Specify your Terraform version

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.99.0" # Specify a compatible AWS provider version
    }
  }
}