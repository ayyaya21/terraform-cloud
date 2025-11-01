# alb.tf

resource "aws_lb" "main" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = [aws_subnet.public_1.id, aws_subnet.public_2.id]

  enable_deletion_protection = false
}

resource "aws_lb_target_group" "main" {
  name        = "${var.project_name}-tg"
  port        = 80 # Port นี้ไม่สำคัญเท่าไหร่ เพราะ ECS จะใช้ Dynamic Port
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "instance" # เพราะเราใช้ EC2 Launch Type

  health_check {
    path = "/api/health" # แก้ไข path นี้ให้เป็น Health Check ของแอปคุณ
  }
}

resource "aws_lb_listener" "main" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }
}
