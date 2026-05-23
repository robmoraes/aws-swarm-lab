resource "aws_key_pair" "cluster" {
  count = var.ssh_public_key == null ? 0 : 1

  key_name   = "${var.name_prefix}-admin"
  public_key = var.ssh_public_key

  tags = {
    Name = "${var.name_prefix}-admin-key"
  }
}

resource "aws_instance" "nodes" {
  for_each = local.nodes

  ami                         = local.ubuntu_ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public[each.value.subnet_index].id
  vpc_security_group_ids      = [aws_security_group.nodes.id]
  associate_public_ip_address = true
  key_name                    = local.key_name

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true

    tags = {
      Name = "${var.name_prefix}-${each.key}-root"
    }
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  tags = {
    Name      = "${var.name_prefix}-${each.key}"
    Role      = each.value.role
    Hostname  = each.key
    SwarmNode = "true"
  }
}
