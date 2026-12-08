provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "DeGems"
      Environment = var.environment
      ManagedBy   = "Terraform"
      Component   = "ProductMedia"
    }
  }
}
