# Bootstrap made the bucket with local state. Now its own state moves into that bucket too.
terraform {
  backend "s3" {
    bucket       = "austin-tfstate-a17e2982490b0ced71c5e12007"
    key          = "bootstrap/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
