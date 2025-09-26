# Production Infrastructure Outputs

# VPC Information
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = module.vpc.vpc_cidr
}

# ALB Security Group Information
output "alb_security_group_id" {
  description = "ID of the ALB security group"
  value       = module.alb_sg.security_group_id
}

# NAT Gateway Information
output "nat_gateway_id" {
  description = "ID of the NAT Gateway"
  value       = module.vpc.nat_gateway_id
}

output "nat_gateway_public_ip" {
  description = "Public IP of the NAT Gateway"
  value       = module.vpc.nat_gateway_public_ip
}

output "private_route_table_id" {
  description = "ID of the private route table"
  value       = module.vpc.private_route_table_id
}

# EFS Information
output "efs_file_system_id" {
  description = "ID of the EFS file system"
  value       = module.vpc.efs_file_system_id
}

output "efs_file_system_dns_name" {
  description = "DNS name of the EFS file system"
  value       = module.vpc.efs_file_system_dns_name
}

output "efs_security_group_id" {
  description = "ID of the EFS security group"
  value       = module.vpc.efs_security_group_id
}

output "private_subnet_id_2" {
  description = "ID of the second private subnet"
  value       = module.vpc.private_subnet_id_2
}

output "private_subnet_ids" {
  description = "List of all private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

# Subnet Information
output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = module.vpc.public_subnet_id
}

output "public_subnet_id_2" {
  description = "ID of the second public subnet"
  value       = module.vpc.public_subnet_id_2
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = module.vpc.private_subnet_id
}

# Security Group Information
output "security_group_id" {
  description = "ID of the security group"
  value       = module.sg.security_group_id
}

# EC2 Information
output "instance_id" {
  description = "ID of the EC2 instance"
  value       = module.ec2.instance_id
}

# Bastion Host Information
output "bastion_instance_id" {
  description = "ID of the bastion host instance"
  value       = module.bastion.bastion_instance_id
}

output "bastion_public_ip" {
  description = "Public IP address of the bastion host"
  value       = module.bastion.bastion_public_ip
}

output "bastion_eip" {
  description = "Elastic IP address of the bastion host"
  value       = module.bastion.bastion_eip
}

output "bastion_ssh_command" {
  description = "SSH command to connect to the bastion host"
  value       = module.bastion.ssh_command
}

output "instance_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = module.ec2.instance_public_ip
}

output "instance_public_dns" {
  description = "Public DNS name of the EC2 instance"
  value       = module.ec2.instance_public_dns
}

# Load Balancer Information
output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.alb.alb_dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = module.alb.alb_zone_id
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = module.alb.alb_arn
}

output "default_target_group_arn" {
  description = "ARN of the default target group"
  value       = module.alb.default_target_group_arn
}

output "customer_target_groups" {
  description = "Map of customer target group ARNs"
  value       = module.alb.customer_target_groups
}

# Customer Application URLs (handled by Nginx)
output "customer_urls" {
  description = "Customer-specific application URLs (routed by Nginx)"
  value = {
    sunair = "https://prd1.iasodoo.net/sunair"
    # Additional customers will be handled by Nginx path routing
  }
}

# S3 Information
output "backup_bucket_name" {
  description = "Name of the S3 backup bucket"
  value       = module.s3_backups.bucket_id
}

output "backup_bucket_arn" {
  description = "ARN of the S3 backup bucket"
  value       = module.s3_backups.bucket_arn
}

# Route53 Information
output "route53_a_record_fqdn" {
  description = "FQDN of the A record"
  value       = module.route53.a_record_fqdn
}

output "route53_zone_id" {
  description = "Route53 hosted zone ID"
  value       = module.route53.zone_id
}

output "route53_name_servers" {
  description = "Route53 name servers for the hosted zone"
  value       = module.route53.zone_name_servers
}

output "wildcard_dns_record" {
  description = "Wildcard DNS record for all subdomains"
  value       = "*.prd1.iasodoo.net"
}

output "route53_dns_summary" {
  description = "Route53 DNS configuration summary"
  value       = module.route53.dns_summary
}

# Application Access URLs
output "application_url" {
  description = "URL to access the Odoo application"
  value       = "http://prd1.iasodoo.net"
}

output "application_url_https" {
  description = "HTTPS URL to access the Odoo application (after SSL setup)"
  value       = "https://prd1.iasodoo.net"
}

output "application_url_alb" {
  description = "Direct ALB URL (fallback)"
  value       = "http://${module.alb.alb_dns_name}"
}

# SSL Certificate Information
output "ssl_certificate_arn" {
  description = "ARN of the SSL certificate for prd1.iasodoo.net"
  value       = aws_acm_certificate_validation.prd1_cert.certificate_arn
}

output "ssl_certificate_status" {
  description = "Status of the SSL certificate"
  value       = aws_acm_certificate.prd1_cert.status
}

# Default Security Services Information
output "config_bucket_name" {
  description = "Name of the AWS Config S3 bucket"
  value       = module.default_security.config_bucket_name
}

output "securityhub_account_id" {
  description = "AWS Security Hub account ID"
  value       = module.default_security.securityhub_account_id
}

output "guardduty_detector_id" {
  description = "AWS GuardDuty detector ID"
  value       = module.default_security.guardduty_detector_id
}

output "security_summary" {
  description = "Summary of security services configuration"
  value       = module.default_security.security_summary
}

# SSH Access Information
output "ssh_command" {
  description = "SSH command to connect to the EC2 instance"
  value       = "ssh -i ~/.ssh/odoo-prod-key.pem ubuntu@${module.ec2.instance_public_ip}"
}

# Summary
output "deployment_summary" {
  description = "Summary of the production deployment"
  value = {
    account_id      = data.aws_caller_identity.current.account_id
    region          = "us-east-1"
    vpc_id          = module.vpc.vpc_id
    instance_id     = module.ec2.instance_id
    bastion_eip     = module.bastion.bastion_eip
    alb_dns_name    = module.alb.alb_dns_name
    application_url = "https://prd1.iasodoo.net"
    customer_urls   = {
      sunair = "https://prd1.iasodoo.net/sunair"
    }
    backup_bucket   = module.s3_backups.bucket_id
    domain_name     = "prd1.iasodoo.net"
    bastion_ssh     = module.bastion.ssh_command
  }
}
