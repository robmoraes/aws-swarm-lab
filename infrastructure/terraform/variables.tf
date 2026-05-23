variable "aws_region" {
  description = "AWS region used by the Docker Swarm lab."
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "Local AWS CLI profile. Use null to rely on environment credentials."
  type        = string
  default     = "personal"
}

variable "project" {
  description = "Logical project tag."
  type        = string
  default     = "portfolio"
}

variable "environment" {
  description = "Environment tag."
  type        = string
  default     = "lab"
}

variable "owner" {
  description = "Owner tag."
  type        = string
  default     = "CarlosMoraes"
}

variable "managed_by" {
  description = "ManagedBy tag."
  type        = string
  default     = "terraform"
}

variable "purpose" {
  description = "Purpose tag."
  type        = string
  default     = "docker-swarm-portfolio"
}

variable "domain_name" {
  description = "Root domain used for DNS and ACM certificate lookup."
  type        = string
  default     = "carlosmoraesrodrigues.dev.br"
}

variable "name_prefix" {
  description = "Prefix used in AWS resource names."
  type        = string
  default     = "carlos-swarm"
}

variable "vpc_cidr" {
  description = "CIDR block for the lab VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the four public subnets."
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24", "10.20.3.0/24", "10.20.4.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 4
    error_message = "Exactly four public subnet CIDR blocks are required."
  }
}

variable "operator_cidr_blocks" {
  description = "CIDR blocks allowed to SSH into the EC2 nodes, for example [\"203.0.113.10/32\"]."
  type        = list(string)
  default     = []
}

variable "existing_key_name" {
  description = "Existing EC2 key pair name to attach to instances. Leave null when creating a key from ssh_public_key."
  type        = string
  default     = null
}

variable "ssh_public_key" {
  description = "Public SSH key material used to create an EC2 key pair. Leave null to use existing_key_name."
  type        = string
  default     = null
  sensitive   = true
}

variable "instance_type" {
  description = "AMD64/x86_64 instance type for managers and workers."
  type        = string
  default     = "t3.micro"
}

variable "ubuntu_ami_id" {
  description = "Pinned Ubuntu Server AMD64 AMI ID. When null, Terraform looks up the latest Ubuntu 24.04 LTS AMI, which may drift over time."
  type        = string
  default     = null
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB."
  type        = number
  default     = 20
}

variable "traefik_target_port" {
  description = "Port exposed on managers for ALB traffic to Traefik."
  type        = number
  default     = 80
}

variable "create_route53_records" {
  description = "Whether Terraform should manage DNS records in Route 53."
  type        = bool
  default     = false
}

variable "create_root_domain_record" {
  description = "Whether Terraform should create an A alias for the root domain. Wildcard DNS is managed separately."
  type        = bool
  default     = false
}

variable "certificate_arn" {
  description = "Existing ACM certificate ARN. When null, Terraform looks up an issued wildcard certificate for domain_name."
  type        = string
  default     = null
}

variable "rds_security_group_id" {
  description = "Optional external RDS security group ID that should allow traffic from cluster nodes."
  type        = string
  default     = null
}

variable "rds_port" {
  description = "Optional RDS port to allow from the cluster nodes."
  type        = number
  default     = 5432
}
