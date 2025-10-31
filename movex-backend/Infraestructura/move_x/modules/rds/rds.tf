resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "rds-subnet-group-db"
  subnet_ids = [var.subnet_private3.id, var.subnet_private4.id]

  tags = {
    Name = "rds"
  }
}

resource "aws_db_parameter_group" "parameter_group" {
  name   = "parameter-group-db"
  family = "mysql8.0"
}

resource "aws_db_instance" "prod_db" {
  identifier              = "move-x-db"
  engine                  = "mysql"
  instance_class          = "db.t4g.micro"
  username                = "prod"
  password                = "1005449469"
  db_subnet_group_name    = aws_db_subnet_group.rds_subnet_group.name
  vpc_security_group_ids  = [aws_security_group.move_x_db_sg.id]
  availability_zone       = "${var.region}a"
  storage_type            = "gp2"
  parameter_group_name    = aws_db_parameter_group.parameter_group.name
  allocated_storage       = 20
  max_allocated_storage   = 1000
  storage_encrypted       = true
  skip_final_snapshot     = true
  enabled_cloudwatch_logs_exports = ["error","audit"]
  publicly_accessible     = true

  tags = {
    Name = "move-x-db"
  }
}

resource "aws_security_group" "move_x_db_sg" {
  name        = "move-x-db-sg"
  description = "SG for RDS move-x-db"
  vpc_id      = var.vpc_name.id

  # habilita acceso solo desde la IP privada especificada
  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["${var.instance_private_ip2}/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
