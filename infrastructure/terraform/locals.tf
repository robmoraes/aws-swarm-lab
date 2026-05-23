locals {
  common_tags = {
    Project     = var.project
    Environment = var.environment
    Owner       = var.owner
    ManagedBy   = var.managed_by
    Purpose     = var.purpose
    Domain      = var.domain_name
  }

  preferred_availability_zones = [
    "${var.aws_region}a",
    "${var.aws_region}b",
    "${var.aws_region}c",
    "${var.aws_region}d",
  ]

  available_preferred_availability_zones = [
    for zone in local.preferred_availability_zones : zone
    if contains(data.aws_availability_zones.available.names, zone)
  ]

  availability_zones = length(local.available_preferred_availability_zones) >= 4 ? slice(local.available_preferred_availability_zones, 0, 4) : slice(data.aws_availability_zones.available.names, 0, 4)

  nodes = {
    manager-1 = {
      role         = "manager"
      subnet_index = 0
    }
    manager-2 = {
      role         = "manager"
      subnet_index = 1
    }
    manager-3 = {
      role         = "manager"
      subnet_index = 2
    }
    worker-1 = {
      role         = "worker"
      subnet_index = 3
    }
    worker-2 = {
      role         = "worker"
      subnet_index = 3
    }
  }

  managers = {
    for name, node in local.nodes : name => node
    if node.role == "manager"
  }

  key_name = var.ssh_public_key != null ? aws_key_pair.cluster[0].key_name : var.existing_key_name

  ubuntu_ami_id = var.ubuntu_ami_id != null ? var.ubuntu_ami_id : data.aws_ami.ubuntu[0].id
}
