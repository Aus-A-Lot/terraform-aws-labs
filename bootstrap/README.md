# bootstrap

Creates the S3 bucket that stores Terraform state for every other project in this repo.

- Versioning on, so earlier state can be recovered
- Encrypted at rest, all public access blocked
- Old versions expire after 90 days
- `prevent_destroy` so it can't be deleted by accident
- Locking uses S3's native lock file (`use_lockfile = true`), so no DynamoDB table is needed

**Cost:** a fraction of a cent per month. State files are a few kilobytes.

This is the only project that keeps its state locally, because the bucket has to exist before anything can use it. Run it once:

```
terraform init
terraform apply
```

Then copy the `state_bucket_name` output into the backend block of the other projects.
