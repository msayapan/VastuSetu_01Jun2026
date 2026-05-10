# VastuSetu — Dev environment
#
# STATUS: Stub. Phase 1 only declares module call sites.
# Phase 7 will fill in real resource definitions once AWS account
# parameters (account IDs, region, CIDR blocks, KMS keys) are provided.

terraform {
  required_version = ">= 1.7.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.40"
    }
  }

  # backend "s3" {
  #   bucket         = "vastusetu-tfstate-dev"
  #   key            = "infra/dev/terraform.tfstate"
  #   region         = "ap-south-1"
  #   dynamodb_table = "vastusetu-tflock"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "VastuSetu"
      Environment = "dev"
      ManagedBy   = "terraform"
    }
  }
}

variable "aws_region" {
  type        = string
  default     = "ap-south-1"
  description = "AWS region for VastuSetu dev environment"
}

# Module call sites (commented; uncomment as modules become available)
#
# module "vpc"          { source = "../../modules/vpc"          environment = "dev" }
# module "aurora"       { source = "../../modules/aurora"       environment = "dev" }
# module "ecs"          { source = "../../modules/ecs-fargate"  environment = "dev" }
# module "ecr"          { source = "../../modules/ecr"          environment = "dev" }
# module "redis"        { source = "../../modules/elasticache"  environment = "dev" }
# module "kafka"        { source = "../../modules/msk"          environment = "dev" }
# module "opensearch"   { source = "../../modules/opensearch"   environment = "dev" }
# module "s3"           { source = "../../modules/s3"           environment = "dev" }
# module "iam"          { source = "../../modules/iam"          environment = "dev" }
