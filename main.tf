# Production Odoo Infrastructure
# Account ID: 490909520969

# VPC Module
module "vpc" {
  source = "../../../terraform_modules/vpc"

  environment        = "prod"
  project           = "odoo"
  vpc_cidr          = "10.1.0.0/16"
  public_subnet_cidr  = "10.1.1.0/24"
  private_subnet_cidr = "10.1.2.0/24"
  availability_zone  = "us-east-1a"
  
  # Add second AZ for ALB and private subnet
  public_subnet_cidr_2  = "10.1.3.0/24"
  private_subnet_cidr_2 = "10.1.4.0/24"
  availability_zone_2   = "us-east-1b"
  
  # Enable NAT Gateway for private subnet internet access
  enable_nat_gateway = true
  
  # Enable EFS for persistent storage
  enable_efs = true
  efs_performance_mode = "generalPurpose"
}

# ALB Security Group Module
module "alb_sg" {
  source = "../../../terraform_modules/alb_security_group"

  environment = "prod"
  project     = "odoo"
  vpc_id      = module.vpc.vpc_id

  tags = {
    Purpose = "ALB security group - allows traffic from internet"
  }
}

# Security Groups Module
module "sg" {
  source = "../../../terraform_modules/sg"

  environment = "prod"
  project     = "odoo"
  vpc_id      = module.vpc.vpc_id
  enable_public_access = true
  enable_https        = true
  enable_ssh          = false  # Disable direct SSH, use bastion instead
  ssh_cidr_blocks     = var.ssh_cidr_blocks
  public_subnet_cidrs = module.vpc.public_subnet_cidrs
  bastion_security_group_id = module.bastion.bastion_security_group_id
}

# EC2 Key Pair Module
module "ec2_key" {
  source = "../../../terraform_modules/ec2_key"

  environment = "prod"
  project     = "odoo"
}

# Default Security Services Module
module "default_security" {
  source = "../../../terraform_modules/default_security"

  name = "odoo-prod"
  
  tags = {
    Environment = "prod"
    Project     = "odoo"
    Purpose     = "Default security services (Config, SecurityHub, GuardDuty)"
  }
}

# Bastion Host Module for secure access
module "bastion" {
  source = "../../../terraform_modules/bastion"

  environment = "prod"
  project     = "odoo"
  vpc_id      = module.vpc.vpc_id
  subnet_id   = module.vpc.public_subnet_id
  ami_id      = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"
  key_name      = module.ec2_key.key_name
  ssh_cidr_blocks = var.ssh_cidr_blocks
  create_eip   = true
  
  tags = {
    Purpose = "Bastion host for secure Odoo access"
  }
}

# SSL Certificate for prd1.iasodoo.net
resource "aws_acm_certificate" "prd1_cert" {
  domain_name               = "prd1.iasodoo.net"
  subject_alternative_names = ["*.prd1.iasodoo.net"]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name        = "prd1.iasodoo.net"
    Environment = "prod"
    Project     = "odoo"
    ManagedBy   = "terraform"
    Purpose     = "SSL certificate for prd1.iasodoo.net and wildcard subdomain"
  }
}

# Certificate validation records
resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.prd1_cert.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = module.route53.zone_id
}

# Certificate validation
resource "aws_acm_certificate_validation" "prd1_cert" {
  certificate_arn         = aws_acm_certificate.prd1_cert.arn
  validation_record_fqdns = [for record in aws_route53_record.cert_validation : record.fqdn]
}

# Application Load Balancer Module
module "alb" {
  source = "../../../terraform_modules/alb"

  environment = "prod"
  project     = "odoo"
  vpc_id      = module.vpc.vpc_id
  subnet_ids  = [module.vpc.public_subnet_id, module.vpc.public_subnet_id_2]
  security_group_id = module.alb_sg.security_group_id
  ssl_certificate_arn = aws_acm_certificate_validation.prd1_cert.certificate_arn
  
  # Default target group (root path)
  default_target_port = 80
  health_check_path = "/"
  
  # Customer-specific routes (handled by Nginx internally)
  customer_routes = {}
  
  # Attach EC2 instance to all target groups
  instance_id = module.ec2.instance_id
  
  tags = {
    Purpose = "Odoo production load balancer with customer path routing"
  }
}

# EC2 Instance Module
module "ec2" {
  source = "../../../terraform_modules/ec2"

  environment = "prod"
  project     = "odoo"
  vpc_id      = module.vpc.vpc_id
  subnet_id   = module.vpc.private_subnet_id
  security_group_id = module.sg.security_group_id
  additional_security_group_ids = [module.vpc.efs_security_group_id]
  ami_id      = data.aws_ami.docker_ubuntu.id
  instance_type = "t3.large"
  key_name      = module.ec2_key.key_name
  
  # User data for EFS mounting and multi-tenant setup
  user_data_template = "../../../terraform_modules/ec2/user_data.sh"
  user_data_vars = {
    efs_dns_name = module.vpc.efs_file_system_dns_name
  }
  
  tags = {
    Purpose = "Odoo production instance with EFS and multi-tenant support"
  }
}

# S3 Bucket for backups
module "s3_backups" {
  source = "../../../terraform_modules/s3_infra"

  environment = "prod"
  project     = "odoo"
  bucket_name = "odoo-prod-backups"
  
  object_expiration_days = 90
  
  tags = {
    Purpose = "Odoo production backups"
  }
}

# Route53 DNS records for production subdomain
module "route53" {
  source = "../../../terraform_modules/route53"

  environment = "prod"
  project     = "odoo"
  
  domain_name = "prd1.iasodoo.net"
  create_zone = true  # Create new hosted zone
  zone_id     = null  # Not needed when creating new zone
  
  # Disable A record - we'll create ALIAS record manually
  create_a_record = false
  
  tags = {
    Purpose = "Odoo production DNS"
  }
}

# ALIAS record pointing to ALB (ALB requires ALIAS, not A record)
# ALIAS record for root domain
resource "aws_route53_record" "alb_alias" {
  zone_id = module.route53.zone_id
  name    = "prd1.iasodoo.net"
  type    = "A"

  alias {
    name                   = module.alb.alb_dns_name
    zone_id                = module.alb.alb_zone_id
    evaluate_target_health = true
  }
}

# Wildcard ALIAS record for all subdomains
resource "aws_route53_record" "alb_wildcard_alias" {
  zone_id = module.route53.zone_id
  name    = "*.prd1.iasodoo.net"
  type    = "A"

  alias {
    name                   = module.alb.alb_dns_name
    zone_id                = module.alb.alb_zone_id
    evaluate_target_health = true
  }
}

# Target Group Attachment for EC2 Instance

# CloudWatch Monitoring (temporarily disabled due to count dependencies)
# module "monitoring" {
#   source = "../../../terraform_modules/monitoring"
# 
#   environment = "prod"
#   project     = "odoo"
#   
#   instance_id = module.ec2.instance_id
#   alb_arn     = module.alb.alb_arn
#   
#   tags = {
#     Purpose = "Odoo production monitoring"
#   }
# }
