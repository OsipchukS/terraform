# Application Load Balancer and Auto Scaling demo

This module extends the existing ALB with an Auto Scaling Group (ASG).
The committed migration.auto.tfvars records the completed migration with legacy
instances disabled. Set the flag to true explicitly only when intentionally
reproducing stage 1 against a deployment that still owns the legacy instances. The ALB,
listener, target group, security groups and their Terraform addresses remain
unchanged. Standalone EC2 resources in the root main.tf are outside this migration.

## Auto Scaling behavior

- Initial/minimum capacity: two t3.micro instances; maximum: four ASG instances.
- CPU target tracking: 50 percent average CPU; scale-in enabled, bounded by minimum.
- Instance warmup and ELB health check grace period: 300 seconds each.
- ELB and EC2 health checks enable replacement of unhealthy ASG members.
- ASG automatically registers/deregisters its instances with the existing target group.
- Launch template preserves Nginx bootstrap, public IP assignment and SSH key.
- IMDSv2 is required; gp3 root volumes are encrypted and deleted on termination.
- Detailed EC2 monitoring is enabled for one-minute CPU metrics and incurs charges.
- AWS creates and manages CloudWatch alarms for the target tracking policy.

The ASG depends on the listener and required network rules. On creation Terraform
waits up to 15 minutes for at least the ASG minimum capacity to pass ALB health
checks. If creation times out, inspect scaling activities and target health before
retrying. Existing legacy targets must not be removed after an unsuccessful apply.

The AMI is pinned to the image used by both existing web instances, avoiding an
unrelated legacy replacement during migration. Update alb_ami_id explicitly when
ready to update images. Launch template updates affect future ASG launches; this
configuration does not automatically refresh already-running ASG instances.

desired_capacity is an initial value. Terraform ignores subsequent changes to it
so ordinary applies do not undo CPU-driven scaling. Change min/max bounds or use
the ASG console/API for later manual desired-capacity changes.

## Stage 1: add ASG while retaining both legacy servers

The variable definition defaults to true, but the committed migration.auto.tfvars
overrides it to false after the completed migration. For stage 1 only, set it to
true in that file. Keep it enabled until ASG health is
verified. No old instance or target attachment is intentionally removed at this
stage. Two new ASG instances are added alongside the two legacy instances: normally
four web instances total, potentially six if the ASG scales to its maximum. Any
standalone root EC2 instances are additional. Temporary overlap incurs charges.

Run manually from the project root (the agent does not execute Terraform):

```powershell
terraform fmt -recursive
terraform init
terraform validate
terraform plan "-target=module.alb_web" "-out=alb-asg-stage1.tfplan"
```

Review the plan before approval. Expected additions are a launch template, an ASG
and a target tracking policy; ASG creates its EC2 members outside individual
Terraform aws_instance resources. Existing ALB, target group, legacy EC2 and legacy
attachments must not be replaced or destroyed. Stop if the plan shows otherwise.
After separate approval, apply the saved stage-1 plan manually.

Verify in the AWS console: ASG has two InService instances; both ASG instance IDs
are Healthy in alb-web-web-tg; the ALB URL returns the expected page. Use outputs
alb_asg_name, alb_asg_instance_ids and alb_legacy_instance_ids to distinguish them.
The existing target group should normally contain four healthy targets initially.

## Stage 2: retire legacy instances only after health verification

After stage 1 succeeds and the two ASG members are confirmed Healthy, obtain
separate approval for legacy removal. Persist the following non-secret setting
in migration.auto.tfvars. This reviewed, single-setting file is versioned:

```hcl
alb_legacy_instances_enabled = false
```

Keep that file for all subsequent runs; removing it would restore the default
true and recreate the old instances. The state is not edited by hand.

Generate another manual plan:

```powershell
terraform plan "-target=module.alb_web" "-out=alb-asg-stage2.tfplan"
```

The reviewed stage-2 plan should remove exactly the two legacy aws_instance.web
resources and their two aws_lb_target_group_attachment.web resources. The ASG,
ALB, listener and target group must remain. Apply only after reviewing that plan
and confirming removal. Then verify two or more healthy ASG targets and the ALB URL.

These targeted plans are for the controlled migration. Later routine changes
require a full plan review, including any unrelated root resources that are not
currently in state. Never apply an older pre-ASG saved plan after this migration.

## Operations and limits

Outputs containing instance IDs/IPs are snapshots from the last Terraform refresh
or apply; they do not update live when AWS scales. The ASG console is authoritative
for current members. The stable entry point is alb_url. Do not create individual
Terraform target attachments for ASG-managed instances.

Stopping or terminating an ASG member can trigger its replacement. Plan failure
tests accordingly; do not expect a manually stopped member to remain stopped.
CPU scaling reacts to sustained CPU metrics, not merely to a few browser refreshes.
ALB health checks are asynchronous, so failure detection can briefly produce errors.

Default VPC public subnets, internet routes and a regional SSH key pair are required.
This remains an HTTP-only demo with the existing accepted SSH ingress settings.
ALB, EC2, public IPv4 addresses, EBS and detailed monitoring can incur charges.
There is no automatic three-day deletion for this project.

Deployment credentials need EC2 launch template and instance actions, Auto Scaling
group/policy actions, existing ELB/SG read-management permissions, and potentially
iam:CreateServiceLinkedRole for autoscaling.amazonaws.com on first use. This module
does not grant its deployer any new IAM permissions automatically.

No credentials are copied to new files. Original main.tf, vars.tf, state and state
backups remain unchanged by this code update. Terraform commands and AWS changes
must be performed manually after plan review.

## References

- https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/autoscaling_group
- https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs/resources/launch_template
- https://docs.aws.amazon.com/autoscaling/ec2/userguide/as-scaling-target-tracking.html
