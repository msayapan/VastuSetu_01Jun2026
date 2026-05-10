# VastuSetu — Staging environment
# STATUS: Stub. See envs/dev/main.tf for structure.

terraform {
  required_version = ">= 1.7.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.40" }
  }
}

provider "aws" {
  region = "ap-south-1"
  default_tags {
    tags = {
      Project     = "VastuSetu"
      Environment = "staging"
      ManagedBy   = "terraform"
    }
  }
}
