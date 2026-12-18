# State lives in the shared S3 bucket made by the bootstrap project, not on this PC.
terraform {
  backend "s3" {
    bucket       = "austin-tfstate-a17e2982490b0ced71c5e12007"
    key          = "aws-vpc-module/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
