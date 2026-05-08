packer {
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = ">= 1.2.0"
    }
  }
}

source "amazon-ebs" "flask_ami" {
  region              = "ap-south-1"
  instance_type       = "t2.micro"
  ssh_username        = "ec2-user"
  ami_name            = "flask-rds-app-{{timestamp}}"
  source_ami_filter {
    filters = {
      name                = "amzn2-ami-hvm-*-x86_64-gp2"
      virtualization-type = "hvm"
      root-device-type    = "ebs"
    }
    owners      = ["amazon"]
    most_recent = true
  }
}

build {
  sources = ["source.amazon-ebs.flask_ami"]

  provisioner "file" {
    source      = "app"
    destination = "/tmp/app"
  }

  provisioner "shell" {
    script = "install.sh"
  }
}
