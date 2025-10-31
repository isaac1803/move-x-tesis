# Load Balancer Application (ALB)
resource "aws_lb" "app-alb" {
  name               = "app-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [var.subnet_public1.id, var.subnet_public2.id]

  enable_deletion_protection = false

  tags = {
    Environment = "app-alb"
  }
}

# Nuevo target group que estaba antes en el NLB (ahora se adapta a ALB - HTTP)
resource "aws_lb_target_group" "app-backend-8080-target-group" {
  name        = "app-backend-8080-tg"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = var.vpc_name.id
  target_type = "instance"
}

resource "aws_lb_target_group_attachment" "app-backend-8080-target-group_attachment" {
  target_group_arn = aws_lb_target_group.app-backend-8080-target-group.arn
  target_id        = aws_instance.backend-server.id
  port             = 8080
}

resource "aws_lb_listener" "app-backend-8080" {
  load_balancer_arn = aws_lb.app-alb.arn
  port              = 8080
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app-backend-8080-target-group.arn
  }
}

# Listener y TG para frontend - puerto 80
resource "aws_lb_target_group" "app-alb-80-target-group" {
  name        = "app-alb-80-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = var.vpc_name.id
  target_type = "instance"
}

resource "aws_lb_target_group_attachment" "app-alb-80-target-group_attachment" {
  target_group_arn = aws_lb_target_group.app-alb-80-target-group.arn
  target_id        = aws_instance.frontend-server.id
  port             = 80
}

resource "aws_lb_listener" "app-alb-80" {
  load_balancer_arn = aws_lb.app-alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app-alb-80-target-group.arn
  }
}
