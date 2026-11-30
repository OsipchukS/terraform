output "alb_dns_name" {
  description = "Public DNS name of the application load balancer"
  value       = module.alb_web.alb_dns_name
}

output "alb_url" {
  description = "HTTP URL of the application load balancer"
  value       = module.alb_web.alb_url
}

output "alb_instance_ids" {
  description = "Snapshot of legacy and running ASG web instance IDs"
  value       = module.alb_web.instance_ids
}

output "alb_instance_private_ips" {
  description = "Snapshot of legacy and running ASG web private IP addresses"
  value       = module.alb_web.instance_private_ips
}

output "alb_instance_public_ips" {
  description = "Snapshot of legacy and running ASG web public IP addresses"
  value       = module.alb_web.instance_public_ips
}

output "alb_asg_name" {
  description = "Auto Scaling Group attached to the ALB target group"
  value       = module.alb_web.asg_name
}

output "alb_asg_instance_ids" {
  description = "Snapshot of running ASG member IDs"
  value       = module.alb_web.asg_instance_ids
}

output "alb_legacy_instance_ids" {
  description = "Original ALB web instances retained until migration is confirmed"
  value       = module.alb_web.legacy_instance_ids
}

output "alb_launch_template_id" {
  description = "Launch template used for ASG web servers"
  value       = module.alb_web.launch_template_id
}
