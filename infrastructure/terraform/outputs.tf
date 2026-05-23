output "region" {
  description = "AWS region used by this stack."
  value       = var.aws_region
}

output "availability_zones" {
  description = "Availability zones used by the cluster."
  value       = local.availability_zones
}

output "ubuntu_ami_id" {
  description = "Ubuntu AMI ID used by the EC2 nodes."
  value       = local.ubuntu_ami_id
}

output "vpc_id" {
  description = "Lab VPC ID."
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs."
  value       = aws_subnet.public[*].id
}

output "nodes" {
  description = "Node data for Ansible inventory generation."
  value = {
    for name, instance in aws_instance.nodes : name => {
      hostname   = name
      role       = local.nodes[name].role
      id         = instance.id
      private_ip = instance.private_ip
      public_ip  = instance.public_ip
      az         = instance.availability_zone
    }
  }
}

output "first_manager" {
  description = "First manager host for Docker Swarm init."
  value = {
    hostname   = "manager-1"
    private_ip = aws_instance.nodes["manager-1"].private_ip
    public_ip  = aws_instance.nodes["manager-1"].public_ip
  }
}

output "alb_dns_name" {
  description = "Public ALB DNS name."
  value       = aws_lb.public.dns_name
}

output "alb_zone_id" {
  description = "Public ALB Route 53 zone ID."
  value       = aws_lb.public.zone_id
}

output "certificate_arn" {
  description = "ACM certificate ARN used by the HTTPS listener."
  value       = local.certificate_arn
}

output "traefik_target_group_arn" {
  description = "Target group ARN for Traefik on manager nodes."
  value       = aws_lb_target_group.traefik.arn
}

output "efs_id" {
  description = "EFS file system ID."
  value       = aws_efs_file_system.shared.id
}

output "efs_dns_name" {
  description = "EFS regional DNS name."
  value       = aws_efs_file_system.shared.dns_name
}

output "nodes_security_group_id" {
  description = "Security group ID attached to cluster nodes."
  value       = aws_security_group.nodes.id
}

output "alb_security_group_id" {
  description = "Security group ID attached to the ALB."
  value       = aws_security_group.alb.id
}

output "efs_security_group_id" {
  description = "Security group ID attached to EFS mount targets."
  value       = aws_security_group.efs.id
}

output "rds_security_group_id" {
  description = "External RDS security group ID, when configured."
  value       = var.rds_security_group_id
}
