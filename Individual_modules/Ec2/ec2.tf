provider "aws" {
  region = "us-east-1"
  
}

resource "aws_vpc" "vpc_a" {
    cidr_block = "10.0.0.0/24"
  tags = {
    Name = "Saiabhiram-vpc"
  }
}
resource "aws_subnet" "public_subnet_a" {
    vpc_id = aws_vpc.vpc_a.id
  cidr_block = "10.0.0.0/25"
  availability_zone = "us-east-1a"
  tags = {
    Name = "Saiabhiram-public-subent"
  }
}
resource "aws_subnet" "private_subnet_a" {
  vpc_id = aws_vpc.vpc_a.id
  cidr_block = "10.0.0.128/25"
  availability_zone = "us-east-1a"
  tags = {
    Name = "Saiabhiram-private-subnet"
  }
}
resource "aws_internet_gateway" "ig_a" {
  vpc_id = aws_vpc.vpc_a.id
  tags = {
    Name = "Saiabhiram-ig"
  }
}
resource "aws_route_table" "public_rt_a" {
    vpc_id = aws_vpc.vpc_a.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.ig_a.id
    }
    tags = {
      Name = "Saiabhiram-public-rt"
    }
}
resource "aws_route_table" "private_rt_a" {
  vpc_id = aws_vpc.vpc_a.id
  tags = {
    Name = "Saiabhiram-private-rt"
  }
}
resource "aws_route_table_association" "public_rt_association" {
    subnet_id = aws_subnet.public_subnet_a.id
    route_table_id = aws_route_table.public_rt_a.id
}
resource "aws_route_table_association" "private_rt_a" {
  subnet_id = aws_subnet.private_subnet_a.id
  route_table_id = aws_route_table.private_rt_a.id
}
resource "aws_security_group" "sg_a" {
  vpc_id = aws_vpc.vpc_a.id
  ingress {
    from_port = 80
    to_port = 80 
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["14.194.142.66/32"]
  }
  ingress {
    from_port = 443
    to_port = 443
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "Saiabhiram-sg-tf"
  }
}
resource "aws_instance" "instance_a" {
  ami = "ami-06b21ccaeff8cd686"
  instance_type = "t2.micro"
  subnet_id = aws_subnet.public_subnet_a.id
  security_groups = [aws_security_group.sg_a.id]
  associate_public_ip_address = true
  user_data = <<-EOF
              #!/bin/bash
              sudo yum update -y
              sudo yum install -y httpd
              sudo systemctl start httpd
              sudo systemctl enable httpd
              echo "<h1>Hello World from $(hostname -f)</h1>" | sudo tee /var/www/html/index.html
              EOF
    tags = {
      Name = "terraform_ec2_a_1"
    }
}