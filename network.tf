resource "aws_vpc" "biniproject" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(local.common_tags, {
    Name = "biniproject-VPC"
  })
}

resource "aws_internet_gateway" "biniproject" {
  vpc_id = aws_vpc.biniproject.id

  tags = merge(local.common_tags, {
    Name = "biniproject-IGW"
  })
}

resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.biniproject.id
  cidr_block              = var.public_subnet_a_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name = "PublicSubnetA"
    Tier = "Public"
  })
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.biniproject.id
  cidr_block              = var.public_subnet_b_cidr
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name = "PublicSubnetB"
    Tier = "Public"
  })
}

resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.biniproject.id
  cidr_block              = var.private_subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "PrivateSubnet"
    Tier = "Private"
  })
}

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = merge(local.common_tags, {
    Name = "NatGatewayEIP"
  })
}

resource "aws_nat_gateway" "biniproject" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public_a.id

  depends_on = [aws_internet_gateway.biniproject]

  tags = merge(local.common_tags, {
    Name = "biniproject-NATGateway"
  })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.biniproject.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.biniproject.id
  }

  tags = merge(local.common_tags, {
    Name = "Public"
  })
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.biniproject.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.biniproject.id
  }

  tags = merge(local.common_tags, {
    Name = "Private"
  })
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}
