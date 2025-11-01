# security_groups.tf

resource "aws_security_group" "alb" {
  name        = "${var.project_name}-sg-alb"
  description = "Allow HTTP from internet"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "ecs_worker" {
  name        = "${var.project_name}-sg-ecs-worker"
  description = "Allow traffic from ALB and SSH"
  vpc_id      = aws_vpc.main.id

  # รับ Traffic จาก ALB (ทุก Port เพราะเราใช้ Dynamic Port)
  ingress {
    from_port       = 0
    to_port         = 0
    protocol        = "-1"
    security_groups = [aws_security_group.alb.id]
  }

  # (Optional) รับ SSH จาก IP ของคุณ
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  # ออกไปได้หมด (เพื่อ Pull Image จาก Docker Hub, คุยกับ DynamoDB)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
