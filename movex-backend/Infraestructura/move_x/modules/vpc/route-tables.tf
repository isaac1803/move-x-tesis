resource "aws_route_table" "Internet-route_table" {

  vpc_id = aws_vpc.vpc_app.id
    
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name = "internet-rt"
  }

}

resource "aws_route_table_association" "Internet-association" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.Internet-route_table.id
}

resource "aws_route_table_association" "Internet-association-1" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.Internet-route_table.id
}

resource "aws_route_table" "Backend_route_table" {

  vpc_id = aws_vpc.vpc_app.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.nat-gw.id
  }

  tags = {
    Name = "backend-rt"
  }

}

resource "aws_route_table_association" "Backend-rt-association" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.Backend_route_table.id
}

resource "aws_route_table_association" "Backend-rt-association-1" {
  subnet_id      = aws_subnet.private_2.id
  route_table_id = aws_route_table.Backend_route_table.id
}

resource "aws_route_table" "DataBase_route_table" {

  vpc_id = aws_vpc.vpc_app.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name = "DataBase-rt"
  }

}

resource "aws_route_table_association" "DataBase-rt-association" {
  subnet_id      = aws_subnet.private_3.id
  route_table_id = aws_route_table.DataBase_route_table.id
}

resource "aws_route_table_association" "DataBase-rt-association-1" {
  subnet_id      = aws_subnet.private_4.id
  route_table_id = aws_route_table.DataBase_route_table.id
}