resource "aws_network_acl" "biniproject" {
  vpc_id = aws_vpc.biniproject.id

  subnet_ids = [
    aws_subnet.public_a.id,
    aws_subnet.public_b.id,
    aws_subnet.private.id
  ]

  # Default allow rules to keep the biniproject resources reachable.
  ingress {
    rule_no    = 100
    protocol   = "-1"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  egress {
    rule_no    = 100
    protocol   = "-1"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  tags = merge(local.common_tags, {
    Name = "biniproject-VPC-NACL"
  })
}

# Optional NACL demonstration rules matching the biniproject concept:
# Rule 98 allows HTTP before rule 99 denies HTTP because NACLs evaluate lowest number first.
resource "aws_network_acl_rule" "allow_http_rule_98" {
  count          = var.create_restrictive_nacl_rules ? 1 : 0
  network_acl_id = aws_network_acl.biniproject.id
  rule_number    = 98
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 80
  to_port        = 80
}

resource "aws_network_acl_rule" "deny_http_rule_99" {
  count          = var.create_restrictive_nacl_rules ? 1 : 0
  network_acl_id = aws_network_acl.biniproject.id
  rule_number    = 99
  egress         = false
  protocol       = "tcp"
  rule_action    = "deny"
  cidr_block     = "0.0.0.0/0"
  from_port      = 80
  to_port        = 80
}
