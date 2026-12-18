# Terraform AWS Labs

Hands-on AWS infrastructure built with Terraform, focused on networking and low-cost, repeatable environments.

| Project | What it builds | Cost |
|---|---|---|
| [aws-refresh](aws-refresh/) | A single S3 bucket to test the init, plan, apply and destroy loop | Free |
| [aws-vpc-module](aws-vpc-module/) | A reusable VPC module, deployed twice as dev and prod | Free |
| [aws-k3s-demo](aws-k3s-demo/) | A single-node k3s Kubernetes cluster serving a load-balanced web app, reusing the VPC module | About 3 cents per hour |

## Requirements

- Terraform 1.17 or later
- AWS CLI signed in to an account (`aws sts get-caller-identity` should work)

## Conventions

- Everything deploys to `us-east-1`.
- No NAT gateways, so the network projects stay free.
- Personal values like your IP go in `terraform.tfvars`, which git ignores. Each project has a `terraform.tfvars.example` to copy.
- Run `terraform destroy` when you finish with a project.
