resource "aws_launch_template" "web" {
  name_prefix            = "${var.name_prefix}-web-"
  description            = "Nginx web servers managed by Auto Scaling"
  image_id               = local.web_ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  update_default_version = true
  user_data              = filebase64("${path.module}/asg-user-data.sh")

  network_interfaces {
    device_index                = 0
    associate_public_ip_address = true
    delete_on_termination       = true
    security_groups             = [aws_security_group.instance.id]
  }

  block_device_mappings {
    device_name = "/dev/sda1"
    ebs {
      volume_size           = var.root_volume_size
      volume_type           = "gp3"
      delete_on_termination = true
      encrypted             = true
    }
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  monitoring {
    enabled = true
  }

  dynamic "tag_specifications" {
    for_each = toset(["instance", "volume"])
    content {
      resource_type = tag_specifications.value
      tags = merge(
        { Name = "${var.name_prefix}-asg-web" },
        var.tags,
      )
    }
  }

  tags = merge({ Name = "${var.name_prefix}-web-template" }, var.tags)
}

resource "aws_autoscaling_group" "web" {
  name_prefix               = "${var.name_prefix}-asg-"
  min_size                  = var.asg_min_size
  desired_capacity          = var.asg_desired_capacity
  max_size                  = var.asg_max_size
  vpc_zone_identifier       = var.subnet_ids
  target_group_arns         = [aws_lb_target_group.web.arn]
  health_check_type         = "ELB"
  health_check_grace_period = var.asg_health_check_grace_period
  default_instance_warmup   = var.asg_instance_warmup
  min_elb_capacity          = var.asg_min_size
  wait_for_capacity_timeout = "15m"

  launch_template {
    id      = aws_launch_template.web.id
    version = tostring(aws_launch_template.web.latest_version)
  }

  dynamic "tag" {
    for_each = merge({ Name = "${var.name_prefix}-asg-web" }, var.tags)
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

  lifecycle {
    ignore_changes = [desired_capacity]

    precondition {
      condition     = var.asg_min_size <= var.asg_desired_capacity && var.asg_desired_capacity <= var.asg_max_size
      error_message = "ASG capacity must satisfy min_size <= desired_capacity <= max_size."
    }
  }

  depends_on = [
    aws_lb_listener.http,
    aws_security_group_rule.instance_egress,
    aws_security_group_rule.instance_http_from_alb,
    aws_security_group_rule.alb_http_ingress,
    aws_security_group_rule.alb_egress,
  ]
}

resource "aws_autoscaling_policy" "cpu" {
  name                   = "${var.name_prefix}-cpu-target"
  autoscaling_group_name = aws_autoscaling_group.web.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = var.asg_cpu_target
  }
}

data "aws_instances" "asg_web" {
  instance_state_names = ["running"]

  filter {
    name   = "tag:aws:autoscaling:groupName"
    values = [aws_autoscaling_group.web.name]
  }

  filter {
    name   = "vpc-id"
    values = [var.vpc_id]
  }

  depends_on = [aws_autoscaling_group.web]
}
