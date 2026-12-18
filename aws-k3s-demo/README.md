# aws-k3s-demo

A single-node Kubernetes cluster (k3s) on EC2, serving a web page across three pods. Refresh the page and the server name changes as Traefik spreads requests between the pods.

**Cost:** roughly 3 cents per hour (t3.small, public IPv4 address and a 20 GB disk). Destroy it when you're done.

## How it fits together

```
Browser (your IP only)
  -> EC2 port 80
  -> Traefik ingress controller (bundled with k3s)
  -> hello service
  -> one of three nginx pods
```

- Reuses `../aws-vpc-module/modules/vpc` for the network
- Ubuntu 24.04, with k3s installed on first boot by `install-k3s.sh` (user data)
- Shell access through **SSM Session Manager**, so there are no SSH keys to manage
- IMDSv2 required on the instance

## Run it

```
cp terraform.tfvars.example terraform.tfvars   # then put your IP in it
terraform init
terraform plan
terraform apply
```

Wait 2 to 3 minutes after apply, then open the `website_url` output. Type `http://` in front of it, because only port 80 is open.

To check on the cluster, connect to the instance with Session Manager and run `sudo kubectl get pods`.
