variable "name" {
  description = "Short name for this environment, like dev or prod"
  type        = string
}

variable "cidr_block" {
  description = "The VPC address range, like 10.10.0.0/16"
  type        = string
}

variable "az_count" {
  description = "How many availability zones to spread subnets across"
  type        = number
  default     = 2
}

variable "admin_cidrs" {
  description = "Named IP ranges allowed in for admin access (SSH and ping). Label = CIDR. Labels can't use apostrophes."
  type        = map(string)
  default     = {}
}
