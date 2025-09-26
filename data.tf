data "aws_caller_identity" "current" {}

data "aws_ami" "docker_ubuntu" {
  most_recent = true
  owners      = ["370519912909"]  # Management account ID
  filter {
    name   = "name"
    values = ["docker-ubuntu-odoo-multitenant-*"]
  }
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}