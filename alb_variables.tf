variable "alb_ssh_cidr_blocks" {
  description = "IPv4 CIDR ranges allowed to SSH to the ALB web instances"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "alb_instance_type" {
  description = "EC2 instance type for the two ALB web servers"
  type        = string
  default     = "t3.micro"
}

variable "alb_root_volume_size" {
  description = "Root EBS volume size for each ALB web instance in GiB"
  type        = number
  default     = 8
}

variable "alb_name_prefix" {
  description = "Prefix for ALB module resource names and Name tags"
  type        = string
  default     = "alb-web"
}

variable "alb_tags" {
  description = "Common tags for the ALB and its web instances"
  type        = map(string)
  default = {
    Project   = "ALBDemo"
    ManagedBy = "Terraform"
  }
}

variable "alb_ami_id" {
  description = "Pinned AMI shared by legacy and ASG web servers during migration"
  type        = string
  default     = "ami-05253e540604dbbae"
}

variable "alb_legacy_instances_enabled" {
  description = "Keep the original two web instances until ASG migration is verified"
  type        = bool
  default     = true
}

variable "alb_asg_min_size" {
  description = "Minimum number of ASG web instances"
  type        = number
  default     = 2
  validation {
    condition     = var.alb_asg_min_size >= 2 && floor(var.alb_asg_min_size) == var.alb_asg_min_size
    error_message = "ASG minimum size must be an integer of at least two."
  }
}

variable "alb_asg_desired_capacity" {
  description = "Initial ASG instance count; subsequent scaling is managed by AWS"
  type        = number
  default     = 2
  validation {
    condition     = var.alb_asg_desired_capacity >= 2 && floor(var.alb_asg_desired_capacity) == var.alb_asg_desired_capacity
    error_message = "Initial desired capacity must be an integer of at least two."
  }
}

variable "alb_asg_max_size" {
  description = "Maximum number of ASG web instances"
  type        = number
  default     = 4
  validation {
    condition     = var.alb_asg_max_size >= 2 && floor(var.alb_asg_max_size) == var.alb_asg_max_size
    error_message = "ASG maximum size must be an integer of at least two."
  }
}

variable "alb_asg_cpu_target" {
  description = "Target average CPU utilization percentage for ASG instances"
  type        = number
  default     = 50
  validation {
    condition     = var.alb_asg_cpu_target > 0 && var.alb_asg_cpu_target < 100
    error_message = "CPU utilization target must be greater than zero and less than 100."
  }
}

variable "alb_asg_instance_warmup" {
  description = "Warmup period before new instances contribute to scaling metrics, in seconds"
  type        = number
  default     = 300
  validation {
    condition     = var.alb_asg_instance_warmup >= 0 && floor(var.alb_asg_instance_warmup) == var.alb_asg_instance_warmup
    error_message = "Instance warmup must be a nonnegative integer."
  }
}

variable "alb_asg_health_check_grace_period" {
  description = "Grace period before ELB health can trigger replacement, in seconds"
  type        = number
  default     = 300
  validation {
    condition     = var.alb_asg_health_check_grace_period >= 0 && floor(var.alb_asg_health_check_grace_period) == var.alb_asg_health_check_grace_period
    error_message = "Health check grace period must be a nonnegative integer."
  }
}
