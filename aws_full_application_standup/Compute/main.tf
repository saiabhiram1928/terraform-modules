
resource "aws_security_group" "alb_sg" {
  vpc_id = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "saiabhiram-tf-alb-sg"
  }
}
resource "aws_security_group_rule" "alb_sg_ingress" {
  count             = length(var.alb_sg_ingress_rule)
  type              = "ingress"
  from_port         = var.alb_sg_ingress_rule[count.index].from_port
  to_port           = var.alb_sg_ingress_rule[count.index].to_port
  cidr_blocks       = var.alb_sg_ingress_rule[count.index].cidr_blocks
  security_group_id = aws_security_group.alb_sg.id
  protocol          = var.alb_sg_ingress_rule[count.index].protocol
}

resource "aws_security_group" "asg_sg" {
  vpc_id = var.vpc_id
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "saiabhiram-tf-asg-sg"
  }
}
resource "aws_security_group_rule" "asg_sg_ingress" {
  count                    = length(var.asg_sg_ingresss_rule)
  type                     = "ingress"
  from_port                = var.asg_sg_ingresss_rule[count.index].from_port
  to_port                  = var.asg_sg_ingresss_rule[count.index].to_port
  protocol                 = var.asg_sg_ingresss_rule[count.index].protocol
  source_security_group_id = aws_security_group.alb_sg.id
  security_group_id        = aws_security_group.asg_sg.id
}
resource "aws_launch_template" "asg-lt" {
  name_prefix   = "asg-lt"
  image_id      = var.ami
  instance_type = var.instance_type
  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.asg_sg.id]
  }
  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "saiabhiram-tf-lt"
    }
  }
  user_data = filebase64("${path.module}/bootstrap.sh")
}
resource "aws_alb" "tf-alb" {
  name                       = "saiabhiram-tf-alb"
  internal                   = false
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.alb_sg.id]
  subnets                    = var.public_subnets
  enable_deletion_protection = false
  tags = {
    Name = "saiabhiram-tf-alb"
  }
}
resource "aws_lb_target_group" "tf-tg" {
  name     = "saiabhiram-tf-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  health_check {
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }
}
resource "aws_lb_listener" "http_lis" {
  load_balancer_arn = aws_alb.tf-alb.arn
  protocol          = "HTTP"
  port              = 80
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tf-tg.arn
  }
}
resource "aws_autoscaling_group" "asg" {
  desired_capacity    = var.desired_capacity
  min_size            = var.min_capacity
  max_size            = var.max_capacity
  vpc_zone_identifier = var.public_subnets
  launch_template {
    id      = aws_launch_template.asg-lt.id
    version = "$Latest"
  }
  target_group_arns         = [aws_lb_target_group.tf-tg.arn]
  health_check_grace_period = 100
  health_check_type         = "ELB"
  tag {
    key                 = "Name"
    value               = "saiabhiram-tf-asg"
    propagate_at_launch = true
  }

}
