# Securing-VPC-Resources-by-Using-Security-Groups

This Terraform project recreates the AWS lab pattern for securing VPC resources by using security groups.

The lab focuses on:

- Public and private subnets
- Route tables, internet gateway, and NAT gateway
- Proxy servers in public subnets
- Application server in a private subnet
- Security group rules using CIDR sources
- Security group rules referencing another security group
- Network ACL rule ordering
- SSH through a bastion host
- Direct private instance access by AWS Systems Manager Session Manager

## Architecture

```text
Internet
   |
Internet Gateway
   |
Public Subnet A                  Public Subnet B
ProxyServer1                     ProxyServer2 / Bastion
   |                              |
   +------------ HTTP ------------+
                 |
Private Subnet
AppServer
```

The proxy servers are publicly reachable on HTTP port 80. They reverse-proxy traffic to the private AppServer.
The AppServer security group allows HTTP only from instances that are members of `ProxySG`.

## Files

```text
versions.tf
provider.tf
variables.tf
data.tf
locals.tf
network.tf
security_groups.tf
nacl.tf
iam.tf
compute.tf
user_data_app.sh
user_data_proxy.sh
outputs.tf
terraform.tfvars.example
README.md
```

## Before you start

Confirm your AWS identity:

```powershell
aws sts get-caller-identity
```

Confirm your AWS region:

```powershell
aws configure get region
```

## Create terraform.tfvars

```powershell
copy terraform.tfvars.example terraform.tfvars
notepad terraform.tfvars
```

For a safer bastion configuration, replace `my_ip_cidr` with your public IP in `/32` format.

Example:

```hcl
my_ip_cidr = "203.0.113.10/32"
```

If you do not have an EC2 key pair and want to use Session Manager only, leave this blank:

```hcl
key_name = ""
```

## Deploy

```powershell
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Type `yes` when prompted.

## Test HTTP access through the proxies

After apply finishes, run:

```powershell
terraform output proxy_server_1_url
terraform output proxy_server_2_url
```

Open both URLs in your browser.

Expected result:

```text
Hello from the private AppServer instance!
```

This confirms that traffic enters through the public proxy servers and reaches the private AppServer.

## Test Session Manager access

Run:

```powershell
terraform output session_manager_command_app_server
```

Then run the returned command.

Example:

```powershell
aws ssm start-session --target i-xxxxxxxxxxxxxxxxx --region us-east-1
```

Inside the session, run:

```bash
sudo sed -i 's/private AppServer instance/private AppServer instance - edited through Session Manager/g' /var/www/html/index.html
```

Refresh the proxy URL in your browser. You should see the updated page.

## Test SSH through bastion

This requires `key_name` to be set to an existing EC2 key pair and the matching private key on your PC.

Example:

```powershell
ssh -A ec2-user@<bastion-public-ip>
ssh ec2-user@<app-server-private-ip>
```

The AppServer is private and has no public IP. SSH works only through the bastion path because `AppServerSG` allows SSH from `BastionSG`.

## Security group design

### ProxySG

Allows inbound HTTP from the internet.

```text
Inbound: TCP 80 from 0.0.0.0/0
Outbound: All traffic
```

### AppServerSG

Allows HTTP from instances that have `ProxySG` attached.

```text
Inbound: TCP 80 from ProxySG
Inbound: TCP 22 from BastionSG
Outbound: All traffic
```

This demonstrates the best-practice pattern of referencing a security group instead of hardcoding source private IPs.

### BastionSG

Allows SSH to the bastion host.

```text
Inbound: TCP 22 from var.my_ip_cidr
Outbound: All traffic
```

For a real production environment, do not use `0.0.0.0/0` for SSH.

## Network ACL demonstration

By default, the NACL allows traffic so the lab works immediately.

To demonstrate NACL rule order, set this in `terraform.tfvars`:

```hcl
create_restrictive_nacl_rules = true
```

This creates:

```text
Rule 98: Allow HTTP
Rule 99: Deny HTTP
```

Because NACLs evaluate lower rule numbers first, rule 98 allows the traffic before rule 99 can deny it.

To simulate an HTTP block, comment out or remove the allow rule 98 resource, then apply again. Traffic to the proxy/app path should time out.

## Clean up

To avoid AWS charges:

```powershell
terraform destroy
```

Type `yes` when prompted.
