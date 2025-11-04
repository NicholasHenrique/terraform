provider "aws" {
  region = var.aws_region
}

# Data source to get available AZs in the region
data "aws_availability_zones" "available" {
  state = "available"
}