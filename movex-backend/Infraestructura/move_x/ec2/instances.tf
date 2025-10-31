resource "tls_private_key" "tls_private_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# KEYS

resource "aws_key_pair" "frontend_server_keys" {
  key_name   = "FEKeys"
  public_key = tls_private_key.tls_private_key.public_key_openssh
}

resource "aws_key_pair" "backend_server_keys" {
  key_name   = "BEKeys"
  public_key = tls_private_key.tls_private_key.public_key_openssh
}

# SERVERS

# frontend-server

resource "aws_instance" "frontend-server" {
  ami           = "ami-0ca4d5db4872d0c28" 
  instance_type = "t2.small"
  key_name = aws_key_pair.frontend_server_keys.key_name
  vpc_security_group_ids = ["${aws_security_group.frontend_server_SG.id}"]
  subnet_id = "${var.subnet_private1.id}"
  iam_instance_profile = aws_iam_instance_profile.frontend_ec2_profile.name
  
  tags = {
    Name = "frontend-server"
  }
}

# backend-server

resource "aws_instance" "backend-server" {
  ami           = "ami-0ca4d5db4872d0c28" 
  instance_type = "t2.small"
  key_name = aws_key_pair.backend_server_keys.key_name
  vpc_security_group_ids = ["${aws_security_group.backend_server_SG.id}"]
  subnet_id = "${var.subnet_private2.id}"
  iam_instance_profile = aws_iam_instance_profile.backend_ec2_profile.name
  
  tags = {
    Name = "backend-server"
  }
}
