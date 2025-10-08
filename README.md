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
