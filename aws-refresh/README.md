# aws-refresh

A warm-up project. It creates one S3 bucket with a random name suffix, so you can check the whole Terraform loop works against your AWS account.

**Cost:** free (an empty bucket costs nothing).

## Run it

```
terraform init
terraform plan
terraform apply
terraform destroy
```

`force_destroy = true` lets `terraform destroy` delete the bucket even if it still has files in it.
