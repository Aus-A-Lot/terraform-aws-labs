output "dev_vpc_id" {
  value = module.dev_vpc.vpc_id
}

output "dev_public_subnets" {
  value = module.dev_vpc.public_subnet_ids
}

output "dev_private_subnets" {
  value = module.dev_vpc.private_subnet_ids
}

output "prod_vpc_id" {
  value = module.prod_vpc.vpc_id
}

output "prod_public_subnets" {
  value = module.prod_vpc.public_subnet_ids
}

output "prod_private_subnets" {
  value = module.prod_vpc.private_subnet_ids
}

output "dev_admin_sg_id" {
  value = module.dev_vpc.admin_sg_id
}
