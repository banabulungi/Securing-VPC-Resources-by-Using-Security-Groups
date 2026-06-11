output "vpc_id" {
  description = "biniproject VPC ID."
  value       = aws_vpc.biniproject.id
}

output "public_subnet_a_id" {
  description = "PublicSubnetA ID."
  value       = aws_subnet.public_a.id
}

output "public_subnet_b_id" {
  description = "PublicSubnetB ID."
  value       = aws_subnet.public_b.id
}

output "private_subnet_id" {
  description = "PrivateSubnet ID."
  value       = aws_subnet.private.id
}

output "proxy_server_1_public_ip" {
  description = "Public IP for ProxyServer1. Open this in a browser to test AppServer access through ProxyServer1."
  value       = aws_instance.proxy_server_1.public_ip
}

output "proxy_server_2_public_ip" {
  description = "Public IP for ProxyServer2. Open this in a browser to test AppServer access through ProxyServer2."
  value       = aws_instance.proxy_server_2.public_ip
}

output "bastion_public_ip" {
  description = "Public IP for Bastion host."
  value       = aws_instance.bastion.public_ip
}

output "app_server_private_ip" {
  description = "Private IP for AppServer."
  value       = aws_instance.app_server.private_ip
}

output "proxy_server_1_url" {
  description = "URL to test AppServer through ProxyServer1."
  value       = "http://${aws_instance.proxy_server_1.public_ip}"
}

output "proxy_server_2_url" {
  description = "URL to test AppServer through ProxyServer2."
  value       = "http://${aws_instance.proxy_server_2.public_ip}"
}

output "session_manager_command_app_server" {
  description = "AWS CLI command to start a Session Manager session to AppServer. Requires Session Manager plugin locally."
  value       = "aws ssm start-session --target ${aws_instance.app_server.id} --region ${var.aws_region}"
}

output "ssh_to_bastion_example" {
  description = "SSH example if key_name is configured and you have the private key locally."
  value       = var.key_name != "" ? "ssh -A ec2-user@${aws_instance.bastion.public_ip}" : "No key_name supplied. Use Session Manager instead."
}
