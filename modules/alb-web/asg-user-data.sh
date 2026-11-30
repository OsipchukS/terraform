#!/bin/bash
set -e
apt-get update -y
apt-get install -y nginx

TOKEN=$(curl -fsS -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -fsS -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
PRIVATE_IP=$(curl -fsS -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-ipv4)
PUBLIC_IP=$(curl -fsS -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-ipv4)
AVAILABILITY_ZONE=$(curl -fsS -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone)
HOSTNAME=$(hostname)

cat > /var/www/html/index.html <<HTML
<!doctype html>
<html lang="en">
  <head><meta charset="utf-8"><title>ALB web instance</title></head>
  <body>
    <h1>Response from $HOSTNAME</h1>
    <ul>
      <li>Instance ID: $INSTANCE_ID</li>
      <li>Hostname: $HOSTNAME</li>
      <li>Private IP: $PRIVATE_IP</li>
      <li>Public IP: $PUBLIC_IP</li>
      <li>Availability Zone: $AVAILABILITY_ZONE</li>
    </ul>
  </body>
</html>
HTML

systemctl enable --now nginx
