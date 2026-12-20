provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source        = "github.com/ericdahl/tf-vpc"
  admin_ip_cidr = var.admin_cidr
}

data "aws_ssm_parameter" "amazon_linux_2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "instance" {
  ami           = data.aws_ssm_parameter.amazon_linux_2023.value
  instance_type = "t2.small"
  subnet_id     = module.vpc.subnet_private1

  vpc_security_group_ids = [
    module.vpc.sg_allow_egress,
  ]

  key_name = var.key_name

  iam_instance_profile = aws_iam_instance_profile.ec2_session_manager.name

  tags = {
    Name = var.name
  }
}

resource "aws_s3_bucket" "ssm_logs" {
  bucket = replace(var.name, "_", "-")
}

