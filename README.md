# tf-aws-infra

Terraform configuration for AWS networking infrastructure.

## Assignment 04
Creates VPC with public and private subnets across 3 availability zones.

## Prerequisites
- AWS CLI configured
- Terraform >= 1.0
- AWS account with VPC permissions

## Usage

### Initialize
```bash
terraform init
```
### plan
```bash
terraform plan
```
### apply
```bash
terraform apply
```
### destroy
```bash
terraform destroy
```

## Resources Created
- 1 VPC
- 3 Public Subnets (across 3 AZs)
- 3 Private Subnets (across 3 AZs)
- 1 Internet Gateway
- 2 Route Tables (public and private)
- 1 Public Route (0.0.0.0/0 → IGW)
- 6 Route Table Associations


## Assignment 05

Terraform configuration for deploying AWS networking infrastructure and EC2 instances with custom AMIs.

## Quick Start

```bash
# Initialize
terraform init

# Plan
terraform plan -var-file="demo.tfvars"

# Deploy
terraform apply -var-file="demo.tfvars"

# Destroy
terraform destroy -var-file="demo.tfvars"
```

## Resources Created

- 1 Application Security Group (ports 22, 80, 443, 8080)
- 1 EC2 Instance with custom AMI


## Testing

```bash
# Get instance IP
terraform output instance_public_ip

# Test health endpoint
curl http://<instance-ip>:8080/healthz

```

## CI/CD

GitHub Actions workflow validates Terraform code on every pull request:
- `terraform fmt -check -recursive`
- `terraform validate`

Branch protection prevents merging if checks fail.


# Assignment 06

## Architecture
- **VPC**: Custom VPC with 3 public and 3 private subnets
- **EC2**: Application server with IAM role for S3 access
- **RDS**: MySQL in private subnet with custom parameter group
- **S3**: UUID-named bucket with encryption and lifecycle policy

## Quick Start
```bash
# Initialize
terraform init

# Deploy
terraform plan
terraform apply

# View outputs
terraform output
```

## Key Resources

### VPC
- CIDR: 10.0.0.0/16
- 3 public subnets (EC2)
- 3 private subnets (RDS)

### EC2
- Custom AMI with application
- IAM instance profile for S3
- User data configures RDS + S3
- Security group: ports 22, 8080

### RDS
- MySQL 8.0, db.t3.micro
- Private subnet, not internet accessible
- Custom parameter group
- Security group source: application SG

### S3
- UUID bucket name
- AES256 encryption
- Lifecycle: STANDARD → STANDARD_IA (30 days)
- Private, force destroy enabled

### IAM
- Role: EC2-S3-Access-Role
- Policy: PutObject, GetObject, DeleteObject, ListBucket

## Outputs
```bash
terraform output instance_public_ip  # EC2 IP
terraform output s3_bucket_name      # S3 bucket
terraform output rds_endpoint        # RDS endpoint
terraform output ami_id_used         # AMI used
```

