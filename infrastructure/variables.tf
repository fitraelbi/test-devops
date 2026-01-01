variable "region" {
  description = "AWS region"
  default     = "us-east-1"
}

variable "instance_type" {
  description = "Type of EC2 instance"
  default     = "t2.micro"
}

variable "ami_id" {
  description = "AMI ID for Ubuntu 22.04 LTS (us-east-1)"
  default     = "ami-0c7217cdde317cfec" # Check for valid AMI in target region
}

variable "instance_count" {
  description = "Number of instances to create"
  default     = 3
}

variable "public_key_path" {
  description = "Path to the SSH public key to be used for the instances"
  default     = "~/.ssh/id_rsa.pub"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for the Subnet"
  default     = "10.0.1.0/24"
}

variable "whitelist_ip" {
  description = "IP CIDR to allow SSH and API access"
  default     = "0.0.0.0/0"
}
