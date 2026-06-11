resource "aws_security_group" "proxy" {
  name        = "ProxySG"
  description = "Allows inbound HTTP from the internet to proxy instances."
  vpc_id      = aws_vpc.biniproject.id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "ProxySG"
  })
}

resource "aws_security_group" "app" {
  name        = "AppServerSG"
  description = "Allows HTTP from instances that are members of ProxySG and SSH from BastionSG."
  vpc_id      = aws_vpc.biniproject.id

  ingress {
    description     = "HTTP from proxy security group"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.proxy.id]
  }

  ingress {
    description     = "SSH from bastion security group"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "AppServerSG"
  })
}

resource "aws_security_group" "bastion" {
  name        = "BastionSG"
  description = "Allows SSH access to bastion host."
  vpc_id      = aws_vpc.biniproject.id

  ingress {
    description = "SSH to bastion"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "BastionSG"
  })
}
