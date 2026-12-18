variable "my_ip" {
  description = "Your public IP with /32 on the end. Set it in terraform.tfvars, which git ignores."
  type        = string
}

variable "instance_type" {
  description = "t3.small has 2 GB of RAM, which k3s needs to be comfortable"
  type        = string
  default     = "t3.small"
}
