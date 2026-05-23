data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "ubuntu" {
  count = var.ubuntu_ami_id == null ? 1 : 0

  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

data "aws_route53_zone" "domain" {
  count        = var.create_route53_records ? 1 : 0
  name         = var.domain_name
  private_zone = false
}

data "aws_acm_certificate" "wildcard" {
  count       = var.certificate_arn == null ? 1 : 0
  domain      = "*.${var.domain_name}"
  statuses    = ["ISSUED"]
  most_recent = true
}
