locals {
  vpc_prefix_2_octets = join(".", slice(split(".", cidrhost(var.vpc_cidr, 0)), 0, 2))
  availability_zones = [for az in data.aws_availability_zones.names.names: az if az != "ap-south-1c"]
  public_subnet_ids = [
    for idx, subnet in var.subnets :
    aws_subnet.subnets[idx].id
    if subnet.public
  ]

  private_subnet_ids = [
    for idx, subnet in var.subnets :
    aws_subnet.subnets[idx].id
    if !subnet.public
  ]
}