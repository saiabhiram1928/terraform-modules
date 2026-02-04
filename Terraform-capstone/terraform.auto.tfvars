vpc_cidr = "10.0.0.0/24"
public_subnet = [{
  availability_zone       = "us-east-1a"
  cidr_block              = "10.0.0.0/26"
  map_public_ip_on_launch = true
  }, {
  availability_zone       = "us-east-1b"
  cidr_block              = "10.0.0.64/26"
  map_public_ip_on_launch = true
}]
private_subnet = [{
  availability_zone = "us-east-1a"
  cidr_block        = "10.0.0.128/26"
  },
  {
    availability_zone = "us-east-1b"
    cidr_block        = "10.0.0.192/26"
}]
ami_id           = "ami-085888a99bd0f7934"
max_capacity     = 4
min_capacity     = 1
desired_capacity = 2
alb_sg_ingress_rule = [{
  cidr_blocks = ["0.0.0.0/0"]
  from_port   = 80
  protocol    = "tcp"
  to_port     = 80
  },
  {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 443
    protocol    = "tcp"
    to_port     = 443
  }
]
asg_sg_ingresss_rule = [{
  from_port = 80
  to_port   = 80
  protocol  = "tcp"
  }, {
  from_port = 443
  to_port   = 443
  protocol  = "tcp"
  }
]
instance_type  = "t2.micro"
log_group_name = "/terraform/httpd_log"
