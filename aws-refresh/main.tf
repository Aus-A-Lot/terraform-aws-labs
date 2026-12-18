terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "practice" {
  bucket_prefix = "austin-tf-refresh-"
  force_destroy = true

  tags = {
    Project = "terraform-refresh"
  }
}

output "bucket_name" {
  value = aws_s3_bucket.practice.bucket
}
