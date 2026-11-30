output "alb_dns_name" {
  description = "Public DNS name of the application load balancer"
  value       = aws_lb.this.dns_name
}

output "alb_url" {
  description = "HTTP URL of the application load balancer"
  value       = "http://${aws_lb.this.dns_name}"
}

output "alb_arn" {
  description = "ARN of the application load balancer"
  value       = aws_lb.this.arn
}

output "target_group_arn" {
  description = "ARN of the web server target group"
  value       = aws_lb_target_group.web.arn
}

output "instance_ids" {
  description = "Snapshot of legacy and currently running ASG instance IDs"
  value       = concat(aws_instance.web[*].id, data.aws_instances.asg_web.ids)
}

output "instance_private_ips" {
  description = "Snapshot of legacy and currently running ASG private IP addresses"
  value       = concat(aws_instance.web[*].private_ip, data.aws_instances.asg_web.private_ips)
}

output "instance_public_ips" {
  description = "Snapshot of legacy and currently running ASG public IP addresses"
  value       = concat(aws_instance.web[*].public_ip, data.aws_instances.asg_web.public_ips)
}

output "asg_name" {
  description = "Name of the Auto Scaling Group"
  value       = aws_autoscaling_group.web.name
}

output "asg_instance_ids" {
  description = "Snapshot of currently running ASG member IDs; refresh to see later scaling"
  value       = data.aws_instances.asg_web.ids
}

output "legacy_instance_ids" {
  description = "Original EC2 instances retained during the first migration stage"
  value       = aws_instance.web[*].id
}

output "launch_template_id" {
  description = "Launch template used by the ASG"
  value       = aws_launch_template.web.id
}
