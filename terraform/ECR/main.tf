terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.58.0"
    }
  }
  backend "s3" {
    bucket = "fincomm-tfstate-ashu2026"
    key    = "fincomm/ecr/terraform.tfstate"
    region = "ap-south-1"
  }
}

provider "aws" {
  region = "ap-south-1"
}


resource "aws_ecr_repository" "service" {
  for_each = toset(["frontend", "product-catalog", "recommendation", "cart"])

  name                 = "fincomm/${each.value}"
  image_tag_mutability = "IMMUTABLE"

## its a setting which makes it impossible to change sha tag build from HEAD on first push.

  force_delete         = true

## this makes teardown really easy - not recommended for production but good enough for demo

  image_scanning_configuration {
    scan_on_push = true
  }
}

moved {
  from = aws_ecr_repository.frontend
  to   = aws_ecr_repository.service["frontend"]
}
