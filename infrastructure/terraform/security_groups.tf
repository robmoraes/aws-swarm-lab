resource "aws_security_group" "alb" {
  name        = "${var.name_prefix}-alb"
  description = "Public HTTP and HTTPS access to the Application Load Balancer"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Forward traffic to cluster nodes"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.name_prefix}-alb-sg"
  }
}

resource "aws_security_group" "nodes" {
  name        = "${var.name_prefix}-nodes"
  description = "Docker Swarm node access"
  vpc_id      = aws_vpc.main.id

  egress {
    description = "Outbound internet access for packages and Docker images"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.name_prefix}-nodes-sg"
  }
}

resource "aws_security_group_rule" "nodes_ssh" {
  count = length(var.operator_cidr_blocks) > 0 ? 1 : 0

  type              = "ingress"
  description       = "SSH from operator fixed IPs"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = var.operator_cidr_blocks
  security_group_id = aws_security_group.nodes.id
}

resource "aws_security_group_rule" "nodes_traefik_from_alb" {
  type                     = "ingress"
  description              = "Traefik from ALB"
  from_port                = var.traefik_target_port
  to_port                  = var.traefik_target_port
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.alb.id
  security_group_id        = aws_security_group.nodes.id
}

resource "aws_security_group_rule" "nodes_swarm_management" {
  type                     = "ingress"
  description              = "Docker Swarm management"
  from_port                = 2377
  to_port                  = 2377
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.nodes.id
  security_group_id        = aws_security_group.nodes.id
}

resource "aws_security_group_rule" "nodes_swarm_gossip_tcp" {
  type                     = "ingress"
  description              = "Docker Swarm node communication TCP"
  from_port                = 7946
  to_port                  = 7946
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.nodes.id
  security_group_id        = aws_security_group.nodes.id
}

resource "aws_security_group_rule" "nodes_swarm_gossip_udp" {
  type                     = "ingress"
  description              = "Docker Swarm node communication UDP"
  from_port                = 7946
  to_port                  = 7946
  protocol                 = "udp"
  source_security_group_id = aws_security_group.nodes.id
  security_group_id        = aws_security_group.nodes.id
}

resource "aws_security_group_rule" "nodes_swarm_overlay" {
  type                     = "ingress"
  description              = "Docker Swarm overlay network"
  from_port                = 4789
  to_port                  = 4789
  protocol                 = "udp"
  source_security_group_id = aws_security_group.nodes.id
  security_group_id        = aws_security_group.nodes.id
}

resource "aws_security_group" "efs" {
  name        = "${var.name_prefix}-efs"
  description = "EFS access from Docker Swarm nodes"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "NFS from cluster nodes"
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [aws_security_group.nodes.id]
  }

  tags = {
    Name = "${var.name_prefix}-efs-sg"
  }
}

resource "aws_security_group_rule" "rds_from_nodes" {
  count = var.rds_security_group_id == null ? 0 : 1

  type                     = "ingress"
  description              = "RDS access from Docker Swarm nodes"
  from_port                = var.rds_port
  to_port                  = var.rds_port
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.nodes.id
  security_group_id        = var.rds_security_group_id
}
