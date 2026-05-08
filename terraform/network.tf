resource "aws_vpc" "vpc" {
  cidr_block = var.vpc_cidr
  tags = {
    "Name" = "${var.project}-vpc"
  }
}

resource "aws_subnet" "subnets" {
  count = length(var.subnets)
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = var.subnets[count.index].cidr_block
  availability_zone = element(local.availability_zones,count.index)
  map_public_ip_on_launch = var.subnets[count.index].public

  tags = {
    Name   = var.subnets[count.index].name
    Public = tostring(var.subnets[count.index].public)
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id
  tags = {
    "Name" = "${var.project}-igw"
  }
}

resource "aws_eip" "nat_eip" {
  domain = "vpc"
  tags = {
    "Name" = "${var.project}-eip"
  }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.subnets[0].id
  tags = {
    "Name" = "${var.project}-natgateway"
  }
}

resource "aws_route_table" "rt1" {
  vpc_id = aws_vpc.vpc.id
  tags = {
    "Name" = "${var.project}-rt1"
  }
  route {
    gateway_id = aws_internet_gateway.igw.id
    cidr_block = "0.0.0.0/0"
  }
}

resource "aws_route_table" "rt2" {
  vpc_id = aws_vpc.vpc.id
  tags = {
    "Name" = "${var.project}-rt2"
  }
  route {
    nat_gateway_id = aws_nat_gateway.nat.id
    cidr_block = "0.0.0.0/0"
  }
}

resource "aws_route_table_association" "public_subnet_association" {
  count = length(local.public_subnet_ids)
  route_table_id = aws_route_table.rt1.id
  subnet_id = local.public_subnet_ids[count.index]
}

resource "aws_route_table_association" "private_subnet_association" {
  count = length(local.private_subnet_ids)
  route_table_id = aws_route_table.rt2.id
  subnet_id = local.private_subnet_ids[count.index]
}

resource "aws_security_group" "instance_sg" {
  depends_on = [ aws_security_group.lb_sg ]
  vpc_id = aws_vpc.vpc.id
  tags = {
    "Name" = "instance-vpc"
  }
  ingress {
    security_groups = [aws_security_group.lb_sg.id]
    from_port = 5000
    to_port = 5000
    protocol = "tcp"
  }
  ingress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port = 22
    to_port = 22
    protocol = "tcp"
  }
  egress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port = 0
    to_port = 0
    protocol = "-1"
  }
}

resource "aws_security_group" "lb_sg" {
  vpc_id = aws_vpc.vpc.id
  tags = {
    "Name" = "lb-vpc"
  }
  ingress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port = 80
    to_port = 80
    protocol = "tcp"
  }
  egress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port = 0
    to_port = 0
    protocol = "-1"
  }
}

resource "aws_security_group" "rds_sg" {
  depends_on = [ aws_security_group.instance_sg ]
  vpc_id = aws_vpc.vpc.id
  tags = {
    "Name" = "rds-vpc"
  }
  ingress {
    security_groups = [aws_security_group.instance_sg.id]
    from_port = 3306
    to_port =3306
    protocol = "tcp"
  }
  egress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port = 0
    to_port = 0
    protocol = "-1"
  }
}
 

