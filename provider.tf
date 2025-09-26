# AWS Provider Configuration for Production Account
# Account ID: 490909520969

terraform {
  required_version = ">= 1.9.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.97.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
  profile = "ias_odoo"
  
  # Assume role in production account using existing OrganizationAccountAccessRole
  assume_role {
    role_arn = "arn:aws:iam::490909520969:role/OrganizationAccountAccessRole"
  }
}
