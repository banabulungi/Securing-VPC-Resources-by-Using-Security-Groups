resource "aws_instance" "app_server" {
  ami                         = data.aws_ami.amazon_linux_2.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_ssm_profile.name
  associate_public_ip_address = false
  key_name                    = var.key_name != "" ? var.key_name : null
  user_data                   = file("${path.module}/user_data_app.sh")

  tags = merge(local.common_tags, {
    Name = "AppServer"
    Role = "PrivateApplicationServer"
  })
}

resource "aws_instance" "proxy_server_1" {
  ami                         = data.aws_ami.amazon_linux_2.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public_a.id
  vpc_security_group_ids      = [aws_security_group.proxy.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_ssm_profile.name
  associate_public_ip_address = true
  key_name                    = var.key_name != "" ? var.key_name : null

  user_data = templatefile("${path.module}/user_data_proxy.sh", {
    app_private_ip = aws_instance.app_server.private_ip
  })

  depends_on = [aws_instance.app_server]

  tags = merge(local.common_tags, {
    Name = "ProxyServer1"
    Role = "PublicProxy"
  })
}

resource "aws_instance" "proxy_server_2" {
  ami                         = data.aws_ami.amazon_linux_2.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public_b.id
  vpc_security_group_ids      = [aws_security_group.proxy.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_ssm_profile.name
  associate_public_ip_address = true
  key_name                    = var.key_name != "" ? var.key_name : null

  user_data = templatefile("${path.module}/user_data_proxy.sh", {
    app_private_ip = aws_instance.app_server.private_ip
  })

  depends_on = [aws_instance.app_server]

  tags = merge(local.common_tags, {
    Name = "ProxyServer2"
    Role = "PublicProxy"
  })
}

resource "aws_instance" "bastion" {
  ami                         = data.aws_ami.amazon_linux_2.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public_b.id
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_ssm_profile.name
  associate_public_ip_address = true
  key_name                    = var.key_name != "" ? var.key_name : null

  user_data = <<-EOF
    #!/bin/bash
    set -eux
    yum update -y
    hostnamectl set-hostname bastion
  EOF

  tags = merge(local.common_tags, {
    Name = "Bastion"
    Role = "BastionHost"
  })
}
