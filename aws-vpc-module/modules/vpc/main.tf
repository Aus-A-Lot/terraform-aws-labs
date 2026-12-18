# Look up the availability zones in whatever region we're in
data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, var.az_count)
}

resource "aws_vpc" "this" {
  cidr_block           = var.cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${var.name}-vpc" }
}

# Public subnets: x.x.0.0/24, x.x.1.0/24
resource "aws_subnet" "public" {
  count                   = var.az_count
  vpc_id                  = aws_vpc.this.id
  cidr_block              = cidrsubnet(var.cidr_block, 8, count.index)
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = false

  tags = { Name = "${var.name}-public-${local.azs[count.index]}" }
}

# Private subnets: x.x.10.0/24, x.x.11.0/24
resource "aws_subnet" "private" {
  count             = var.az_count
  vpc_id            = aws_vpc.this.id
  cidr_block        = cidrsubnet(var.cidr_block, 8, count.index + 10)
  availability_zone = local.azs[count.index]

  tags = { Name = "${var.name}-private-${local.azs[count.index]}" }
}

# Internet gateway is free. No NAT gateway, on purpose, to keep cost at zero.
resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.name}-igw" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = { Name = "${var.name}-public-rt" }
}

resource "aws_route_table_association" "public" {
  count          = var.az_count
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# Private route table: local routing only, no way out to the internet
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.name}-private-rt" }
}

resource "aws_route_table_association" "private" {
  count          = var.az_count
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

# Lock down the default security group so nothing uses it by accident
resource "aws_default_security_group" "this" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.name}-default-sg-locked" }
}

# Admin security group: lets your own IP in for SSH and ping.
# Attach this to an instance on purpose. The default group stays locked.
resource "aws_security_group" "admin" {
  name        = "${var.name}-admin-sg"
  description = "Admin access from trusted IPs"
  vpc_id      = aws_vpc.this.id

  tags = { Name = "${var.name}-admin-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "admin_ssh" {
  for_each          = var.admin_cidrs
  security_group_id = aws_security_group.admin.id
  cidr_ipv4         = each.value
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  description       = "SSH from ${each.key}"
  tags              = { Name = "${each.key} SSH" }
}

resource "aws_vpc_security_group_ingress_rule" "admin_ping" {
  for_each          = var.admin_cidrs
  security_group_id = aws_security_group.admin.id
  cidr_ipv4         = each.value
  ip_protocol       = "icmp"
  from_port         = -1
  to_port           = -1
  description       = "Ping from ${each.key}"
  tags              = { Name = "${each.key} ping" }
}

resource "aws_vpc_security_group_egress_rule" "admin_out" {
  security_group_id = aws_security_group.admin.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "Allow all outbound"
}
