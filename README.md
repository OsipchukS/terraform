# Terraform EC2, ALB and Auto Scaling demo

AWS infrastructure for Europe (Stockholm), eu-north-1. The configuration keeps
the original standalone EC2 demo and adds a separate Application Load Balancer
with Nginx servers managed by an Auto Scaling Group.

## ALB and Auto Scaling

- Public HTTP ALB with an existing target group and health checks.
- ASG initial/minimum capacity: 2 t3.micro instances; maximum: 4.
- Target tracking: 50% average CPU utilization.
- Instance warmup and ELB health check grace period: 300 seconds.
- Launch template with the Nginx identification page, IMDSv2, encrypted gp3
  root volumes and detailed EC2 monitoring.
- Automatic target registration and replacement of unhealthy ASG members.

The two original ALB web instances were retired after both ASG members became
Healthy. The checked-in migration.auto.tfvars contains only
alb_legacy_instances_enabled = false and preserves that completed migration.
Do not remove it: the variable definition otherwise defaults to true.

The standalone aws_instance.primary resources in main.tf are separate from the
ALB targets. A full plan can propose creating them if they are not tracked in
your state. Review the scope carefully before applying.

## Files

- main.tf and vars.tf: original standalone EC2 demo and shared provider inputs.
- alb.tf, alb_variables.tf and alb_outputs.tf: ALB module integration.
- modules/alb-web/: ALB, target group, launch template, ASG and CPU scaling policy.
- README_ALB.md: staged migration instructions and operational details.
- migration.auto.tfvars: reviewed non-secret setting disabling legacy ALB instances.
- .terraform.lock.hcl: provider version/checksum lock.
- secrets.tfvars.example: placeholder authentication template.

## Authentication and state

Actual credentials are excluded from this repository. Credential inputs have no
defaults and are marked sensitive. Supply them through local secrets.auto.tfvars
created from secrets.tfvars.example, or TF_VAR_aws_access_key and
TF_VAR_aws_secret_key in the current process environment. Standard AWS_* variables
alone do not satisfy these required Terraform input variables.

Never commit real tfvars credentials, private keys, Terraform state, saved plans,
environment files or provider binaries. The only committed real tfvars file is
the reviewed one-boolean migration.auto.tfvars; all other real tfvars are ignored.

The backend is local to the project directory. Cloning this repository does not
restore the state of the deployed infrastructure. Securely retain the correct
existing state; do not apply a fresh clone against existing resources without
reviewing state ownership and the resulting plan.

## Manual verification

Run Terraform manually from the project root:

~~~powershell
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan
~~~

Review and approve the complete plan before applying it. Targeted plans described
in README_ALB.md were for the staged migration and recovery; they are not a
replacement for reviewing routine full-configuration plans.

The ALB URL is available through terraform output -raw alb_url. Instance ID/IP
outputs are snapshots from the last refresh/apply; use the ASG console for live
membership.

## Verification performed

- Terraform fmt, init and validate succeeded on the deployment machine.
- Stage 1 created the launch template, ASG and CPU policy without replacing ALB
  or legacy instances.
- A transient initial service-role error was followed by successful AWS launches.
  After confirming the group was functioning, its Terraform taint marker was
  cleared manually and a fresh plan completed the remaining CPU policy.
- Stage 2 removed two legacy EC2 instances and their target attachments.
- Subsequent AWS checks confirmed two ASG members InService and Healthy.
- Six HTTP requests returned 200 OK and reached both ASG instances.

CPU-driven scale-out/scale-in and replacement of an ASG member have not yet been
tested under load. Those behaviors are configured, not demonstrated by the HTTP
checks. The previously demonstrated failure test used the old standalone ALB
targets before the migration.

## Limitations and costs

This is an HTTP-only demo with intentionally public SSH ingress settings.
Default VPC public subnets and the existing regional SSH key pair are required.
The selected AMI is pinned to the deployed Ubuntu image. Template changes affect
future launches; this configuration does not automatically roll existing members.

ALB, EC2, public IPv4 addresses, EBS and detailed monitoring may incur charges.
There is no automatic three-day deletion for this project.
