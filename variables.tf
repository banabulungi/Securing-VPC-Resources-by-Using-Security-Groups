variable "project_name" {
  description = "Project name used for resource naming."
  type        = string
  default     = "Securing-VPC-Resources-by-Using-Security-Groups"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "Stage"
}

variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the Lab VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_a_cidr" {
  description = "CIDR block for PublicSubnetA."
  type        = string
  default     = "10.0.1.0/24"
}

variable "public_subnet_b_cidr" {
  description = "CIDR block for PublicSubnetB."
  type        = string
  default     = "10.0.2.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR block for PrivateSubnet."
  type        = string
  default     = "10.0.3.0/24"
}

variable "my_ip_cidr" {
  description = "Your public IP in CIDR notation for SSH to bastion. Example: 203.0.113.10/32. For lab only, you can use 0.0.0.0/0, but it is not recommended."
  type        = string
  default     = "0.0.0.0/0"
}

variable "instance_type" {
  description = "EC2 instance type for the proxy, bastion, and app servers."
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "Optional existing EC2 key pair name for SSH. Leave empty to use Session Manager only."
  type        = string
  default     = ""
}

variable "create_restrictive_nacl_rules" {
  description = "When true, creates NACL HTTP allow/deny rules that demonstrate rule order. Keep false initially so website tests work."
  type        = bool
  default     = false
}
