data "aws_ami" "ami" {
  owners = [ "361769558190" ]
  most_recent = true
  filter {
    name = "name"
    values = ["flask-rds-app-*"]
  }
  filter {
    name = "virtualization-type"
    values = ["hvm"]
  }
  filter {
    name = "root-device-type"
    values = ["ebs"]
  }
}

data "aws_availability_zones" "names" {
  state = "available"
}

data "aws_caller_identity" "current" {
  
}