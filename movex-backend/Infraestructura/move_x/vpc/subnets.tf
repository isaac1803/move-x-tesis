resource "aws_subnet" "public_1" {
    vpc_id = aws_vpc.vpc_app.id
    cidr_block = "10.0.1.0/24"
    availability_zone = "${var.region}a"

  tags = {
    Name = "10.0.1.0 - ${var.region}a - public 1"
  }

}

resource "aws_subnet" "public_2" {
    vpc_id = aws_vpc.vpc_app.id
    cidr_block = "10.0.2.0/24"
    availability_zone = "${var.region}b"

  tags = {
    Name = "10.0.2.0 - ${var.region}b - public 2"
  }

}

resource "aws_subnet" "private_1" {
    vpc_id = aws_vpc.vpc_app.id
    cidr_block = "10.0.3.0/24"
    availability_zone = "${var.region}a"

  tags = {
    Name = "10.0.3.0 - ${var.region}a - private 1"
  }

}

resource "aws_subnet" "private_2" {
    vpc_id = aws_vpc.vpc_app.id
    cidr_block = "10.0.4.0/24"
    availability_zone = "${var.region}b"

  tags = {
    Name = "10.0.4.0 - ${var.region}b - private 2"
  }

}

resource "aws_subnet" "private_3" {
    vpc_id = aws_vpc.vpc_app.id
    cidr_block = "10.0.5.0/24"
    availability_zone = "${var.region}a"

  tags = {
    Name = "10.0.5.0 - ${var.region}a - private 3"
  }

}

resource "aws_subnet" "private_4" {
    vpc_id = aws_vpc.vpc_app.id
    cidr_block = "10.0.6.0/24"
    availability_zone = "${var.region}b"

  tags = {
    Name = "10.0.6.0 - ${var.region}b - private 4"
  }

}
