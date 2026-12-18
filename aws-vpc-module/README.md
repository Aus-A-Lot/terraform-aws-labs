# aws-vpc-module

A reusable VPC module, called twice to build matching **dev** and **prod** networks.

**Cost:** free. VPCs, subnets, route tables, internet gateways and security groups have no hourly charge. There is deliberately no NAT gateway.

## What each VPC gets

- Two public and two private subnets, spread across two availability zones
- An internet gateway and a public route table
- A private route table with no route out to the internet
- The **default security group locked down** with no rules, so anything launched without a group can't talk to anything (CIS benchmark check)
- An **admin security group** that allows SSH and ping only from named, trusted IPs

| Environment | CIDR | Admin access |
|---|---|---|
| dev | 10.10.0.0/16 | Your IP |
| prod | 10.20.0.0/16 | None |

## Layout

```
main.tf              Calls the module for dev and prod
outputs.tf           VPC and subnet IDs
variables.tf         my_ip
modules/vpc/         The module itself
```

## Run it

```
cp terraform.tfvars.example terraform.tfvars   # then put your IP in it
terraform init
terraform plan
terraform apply
```

Adding another environment is a few lines in `main.tf` with a new name and CIDR.
