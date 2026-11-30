data "aws_vpc" "alb_default" {
  default = true
}

data "aws_subnets" "alb_default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.alb_default.id]
  }

  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

module "alb_web" {
  source = "./modules/alb-web"

  vpc_id                        = data.aws_vpc.alb_default.id
  subnet_ids                    = data.aws_subnets.alb_default.ids
  key_name                      = var.aws_key_name
  ssh_cidr_blocks               = var.alb_ssh_cidr_blocks
  instance_type                 = var.alb_instance_type
  root_volume_size              = var.alb_root_volume_size
  name_prefix                   = var.alb_name_prefix
  tags                          = var.alb_tags
  ami_id                        = var.alb_ami_id
  legacy_instances_enabled      = var.alb_legacy_instances_enabled
  asg_min_size                  = var.alb_asg_min_size
  asg_desired_capacity          = var.alb_asg_desired_capacity
  asg_max_size                  = var.alb_asg_max_size
  asg_cpu_target                = var.alb_asg_cpu_target
  asg_instance_warmup           = var.alb_asg_instance_warmup
  asg_health_check_grace_period = var.alb_asg_health_check_grace_period
}
