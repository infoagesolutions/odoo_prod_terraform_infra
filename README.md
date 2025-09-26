# Production Environment - Odoo Infrastructure
# Account ID: 490909520969
# Domain: prd1.iasodoo.net

## Current Status ✅

### Infrastructure Deployed
- ✅ **VPC**: Multi-AZ setup with public/private subnets
- ✅ **EC2 Instance**: `i-03b845cbce7174b92` (Docker Ubuntu Odoo AMI) - **ENCRYPTED EBS**
- ✅ **Application Load Balancer**: `odoo-prod-alb-1926500544.us-east-1.elb.amazonaws.com` (simplified - forwards to Nginx)
- ✅ **Route53**: Dedicated hosted zone `Z087107718V1JFLCCZ1HZ` for `prd1.iasodoo.net`
- ✅ **DNS Delegation**: NS records in main `iasodoo.net` zone
- ✅ **S3 Backups**: `odoo-prod-backups-rrsu`
- ✅ **Security Groups**: 
  - **ALB Security Group**: `sg-020b642a72cbe5a61` (allows traffic from internet 0.0.0.0/0)
  - **EC2 Security Group**: `sg-0593f118ab099274a` (restricted to public subnets only)
- ✅ **IMDSv2**: Enabled on EC2 instances for enhanced security
- ✅ **Bastion Host**: `i-04fb1885c873d60a1` (Amazon Linux 2023) with EIP `3.219.189.22` - **ENCRYPTED EBS**
- ✅ **SSL Certificate**: Valid HTTPS certificate for `prd1.iasodoo.net` and `*.prd1.iasodoo.net`
- ✅ **Wildcard DNS**: `*.prd1.iasodoo.net` → ALB (automatic customer subdomain routing)
- ✅ **SecurityHub**: Active with CIS AWS Foundations Benchmark v1.4.0
- ✅ **GuardDuty**: Threat detection enabled
- ✅ **Config Bucket**: `config-84b101f8` (encrypted S3 bucket)
- ✅ **NAT Gateway**: `nat-00a54ab55ae0323e1` with EIP `52.1.22.75`
- ✅ **EFS**: `fs-000f7b4baeb5c8c41` encrypted persistent storage
- ✅ **Second Private Subnet**: `subnet-0d192b2355accba8d` (10.1.4.0/24) in us-east-1b
- ✅ **EBS Encryption**: All EC2 instances now have encrypted root volumes

### Recent Changes
- **Wildcard DNS & SSL Security**: Deployed wildcard DNS (*.prd1.iasodoo.net) with SSL certificate covering both prd1.iasodoo.net and *.prd1.iasodoo.net
- **ALB Security Group Fix**: Created dedicated ALB security group allowing traffic from internet (0.0.0.0/0)
- **ALB Architecture Simplification**: Removed path-based routing from ALB, now forwards all traffic to Nginx on port 80
- **Security Group Separation**: ALB uses dedicated security group, EC2 remains restricted to public subnets only
- **EBS Encryption**: Applied encryption to all EC2 root volumes (instances replaced)
- **EFS & Multi-AZ**: Deployed encrypted EFS with mount targets in both private subnets
- **NAT Gateway**: Deployed for private subnet internet access
- **Security Services**: Deployed SecurityHub and GuardDuty
- **SSL/HTTPS**: Configured HTTPS with automatic HTTP redirect
- **Security Groups**: Locked down to public subnets only (more secure)
- **Bastion Host**: Deployed Amazon Linux 2023 bastion host
- **IMDSv2**: Enabled on EC2 instances
- **DNS Setup**: Complete with ALIAS record to ALB

## Application Access
- **Primary URL**: `https://prd1.iasodoo.net` (HTTPS with SSL)
- **HTTP Redirect**: `http://prd1.iasodoo.net` → `https://prd1.iasodoo.net`
- **Customer URLs**: 
  - **SunAir**: `https://prd1.iasodoo.net/sunair` (handled by Nginx)
- **Fallback URL**: `http://odoo-prod-alb-1926500544.us-east-1.elb.amazonaws.com`
- **Architecture**: ALB → Nginx (port 80) → Customer containers (port 8069)

## Next Steps
1. ✅ **Deploy Bastion Host**: Secure access to Odoo instance
2. ✅ **SSL Setup**: Configure HTTPS certificates
3. ✅ **Security Services**: Deploy SecurityHub and GuardDuty
4. **Ansible Agent**: Deploy Odoo application configuration
5. **AWS Config**: Enable Config service (requires manual setup)

## Key Resources
- **Account ID**: `490909520969`
- **Region**: `us-east-1`
- **VPC ID**: `vpc-0f6d65232a0231965`
- **Instance ID**: `i-00ffd2b8ede9e5761`
- **Bastion Host**: `i-04fb1885c873d60a1`
- **Bastion EIP**: `3.219.189.22`
- **Route53 Zone**: `Z087107718V1JFLCCZ1HZ`
- **ALB DNS**: `odoo-prod-alb-1926500544.us-east-1.elb.amazonaws.com`
- **SSL Certificate**: `arn:aws:acm:us-east-1:490909520969:certificate/d3fd2dba-0366-40be-bd5a-9696f280c031` (covers prd1.iasodoo.net and *.prd1.iasodoo.net)
- **SecurityHub**: `490909520969`
- **GuardDuty**: `0c1d1c61dc63492f90ad509d35bc744a`
- **Config Bucket**: `config-84b101f8`
- **NAT Gateway**: `nat-00a54ab55ae0323e1`
- **NAT Gateway EIP**: `52.1.22.75`
- **Private Route Table**: `rtb-02c98a06cf0a4ca12`
- **EFS File System**: `fs-000f7b4baeb5c8c41`
- **EFS DNS Name**: `fs-000f7b4baeb5c8c41.efs.us-east-1.amazonaws.com`
- **EFS Security Group**: `sg-071c74b0d87110942`
- **Second Private Subnet**: `subnet-0d192b2355accba8d`

## Deployment Notes
- **AMI**: Custom Docker Ubuntu Odoo image (ami-0bc154287e55086e8)
- **Bastion AMI**: Amazon Linux 2023 (ami-016ff47edc0224f3c)
- **Access**: SSH through bastion host only (`ec2-user@3.219.189.22`)
- **Security**: IMDSv2 enabled, private subnet deployment
- **HTTPS**: SSL certificate issued and configured
- **Security Monitoring**: SecurityHub + GuardDuty active
- **Network Security**: Traffic restricted to public subnets only
- **NAT Gateway**: Private subnet internet access enabled
- **EFS**: Encrypted persistent storage for Odoo data
- **Multi-AZ**: High availability across two availability zones
- **EBS Encryption**: All EC2 root volumes encrypted with AWS managed keys