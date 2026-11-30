variable "vpc_id" {
  description = "ID of the VPC where the ALB and web instances are created"
  type        = string
}

variable "subnet_ids" {
  description = "Public subnet IDs in at least two Availability Zones"
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "Provide at least two public subnet IDs in different Availability Zones."
  }
}

variable "key_name" {
  description = "Name of the existing EC2 key pair used for SSH access"
  type        = string
}

variable "ssh_cidr_blocks" {
  description = "IPv4 CIDR ranges allowed to SSH to the web instances"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "instance_type" {
  description = "EC2 instance type for the two Ubuntu web servers"
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "Root EBS volume size for each web instance in GiB"
  type        = number
  default     = 8
}

variable "name_prefix" {
  description = "Prefix used in resource names and Name tags"
  type        = string
  default     = "alb-web"

  validation {
    condition     = length(var.name_prefix) >= 1 && length(var.name_prefix) <= 20
    error_message = "The name prefix must contain between 1 and 20 characters."
  }
}

variable "tags" {
  description = "Common tags applied to taggable module resources"
  type        = map(string)
  default     = {}
}

variable "ami_id" {
  description = "Pinned AMI for web servers; null selects the latest matching Ubuntu image"
  type        = string
  default     = null
}

variable "legacy_instances_enabled" {
  description = "Keep the original two web instances until ASG migration is verified"
  type        = bool
  default     = true
}

variable "asg_min_size" {
  description = "Minimum number of ASG web instances"
  type        = number
  default     = 2
  validation {
    condition     = var.asg_min_size >= 2 && floor(var.asg_min_size) == var.asg_min_size
    error_message = "ASG minimum size must be an integer of at least two."
  }
}

variable "asg_desired_capacity" {
  description = "Initial ASG instance count; subsequent scaling is managed by AWS"
  type        = number
  default     = 2
  validation {
    condition     = var.asg_desired_capacity >= 2 && floor(var.asg_desired_capacity) == var.asg_desired_capacity
    error_message = "Initial desired capacity must be an integer of at least two."
  }
}

variable "asg_max_size" {
  description = "Maximum number of ASG web instances"
  type        = number
  default     = 4
  validation {
    condition     = var.asg_max_size >= 2 && floor(var.asg_max_size) == var.asg_max_size
    error_message = "ASG maximum size must be an integer of at least two."
  }
}

variable "asg_cpu_target" {
  description = "Target average CPU utilization percentage for ASG instances"
  type        = number
  default     = 50
  validation {
    condition     = var.asg_cpu_target > 0 && var.asg_cpu_target < 100
    error_message = "CPU utilization target must be greater than zero and less than 100."
  }
}

variable "asg_instance_warmup" {
  description = "Warmup period before new instances contribute to scaling metrics, in seconds"
  type        = number
  default     = 300
  validation {
    condition     = var.asg_instance_warmup >= 0 && floor(var.asg_instance_warmup) == var.asg_instance_warmup
    error_message = "Instance warmup must be a nonnegative integer."
  }
}

variable "asg_health_check_grace_period" {
  description = "Grace period before ELB health can trigger replacement, in seconds"
  type        = number
  default     = 300
  validation {
    condition     = var.asg_health_check_grace_period >= 0 && floor(var.asg_health_check_grace_period) == var.asg_health_check_grace_period
    error_message = "Health check grace period must be a nonnegative integer."
  }
}
