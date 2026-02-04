resource "aws_security_group" "alb_sg" {
  vpc_id = var.vpc_id
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  dynamic "ingress" {
    for_each = var.alb_sg_ingress_rule
    content {
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
    }
  }
  tags = {
    Name = "alb-sg"
  }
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
    resource_name = "asg-sg"
  }
}
resource "aws_security_group_rule" "asg_sg_rule" {
  count                    = length(var.asg_sg_ingresss_rule)
  security_group_id        = aws_security_group.asg_sg.id
  from_port                = var.asg_sg_ingresss_rule[count.index].from_port
  to_port                  = var.asg_sg_ingresss_rule[count.index].to_port
  protocol                 = var.asg_sg_ingresss_rule[count.index].protocol
  type                     = "ingress"
  source_security_group_id = aws_security_group.alb_sg.id
}
resource "aws_security_group_rule" "asg_ssh_rule" {
  security_group_id = aws_security_group.asg_sg.id
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  type              = "ingress"
  cidr_blocks       = [var.vpc_cidr]
}

resource "aws_launch_template" "asg_lt" {
  name_prefix   = "asg-lt"
  image_id      = var.ami_id
  instance_type = var.instance_type
  key_name      = "saiamhiram-host"
  user_data = base64encode(<<-EOF
    #!/bin/bash
    sudo yum update -y
    sudo yum install -y httpd
    sudo yum install -y amazon-cloudwatch-agent
    sudo systemctl start httpd
    sudo systemctl enable httpd
    cd /var/www/html/
    sudo touch index.html
    sudo chmod 777 index.html
    echo "<h1>Hello World from $(hostname -f)</h1>" | sudo tee /var/www/html/index.html
  EOF
  )
  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.asg_sg.id]
  }
  iam_instance_profile {
    name = var.iam_instance_profile
  }
  tag_specifications {
    resource_type = "instance"
    tags = {
      resource_name = "asg-lt-tf"
    }
  }
}
resource "aws_alb" "tf-alb" {
  name                       = "saiabhiram-tf-alb"
  internal                   = false
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.alb_sg.id]
  subnets                    = var.public_subnet_id
  enable_deletion_protection = false
  tags = {
    Name = "terraform-alb"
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
  name                = "saiabhiram-terraform-asg"
  desired_capacity    = var.desired_capacity
  min_size            = var.min_capacity
  max_size            = var.max_capacity
  vpc_zone_identifier = var.private_subnet_id
  launch_template {
    id      = aws_launch_template.asg_lt.id
    version = "$Latest"
  }
  target_group_arns         = [aws_lb_target_group.tf-tg.arn]
  health_check_grace_period = 100
  health_check_type         = "ELB"
}

