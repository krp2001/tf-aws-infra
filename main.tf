# Generate unique identifier for this deployment
resource "random_id" "deployment" {
  byte_length = 4
}

# Local variables
locals {
  deployment_id = random_id.deployment.hex

  # Common tags applied to all resources
  common_tags = {
    Environment  = var.environment
    Owner        = var.owner
    ManagedBy    = "Terraform"
    DeploymentId = local.deployment_id
  }
}

# Data source to get available AZs
data "aws_availability_zones" "available" {
  state = "available"
}