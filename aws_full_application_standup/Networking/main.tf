

resource "aws_vpc" "vpc_a" {
   cidr_block = var.main_cidr
   tags = {
     Name  = "saiabhiram-tf-vpc"
   }
}
resource "aws_subnet" "public_subnet_1a" {
  cidr_block = var.pub_sub_1a_cidr
  availability_zone = "us-east-1a"
  vpc_id = aws_vpc.vpc_a.id
  map_public_ip_on_launch = true
  tags = {
    Name = "public-subnet-1a"
  }
}
resource "aws_subnet" "public_subnet_2a" {
  cidr_block = var.pub_sub_2a_cidr
  vpc_id = aws_vpc.vpc_a.id
  availability_zone = "us-east-1b"
  map_public_ip_on_launch = true
  tags = {
    Name = "public-subnet-2a"
  }
}
resource "aws_subnet" "private_subnet_1a" {
  cidr_block = var.pri_sub_1a_cidr
  availability_zone = "us-east-1a"
  vpc_id = aws_vpc.vpc_a.id
  tags = {
    Name = "private-subnet-1a"
  }
}
resource "aws_subnet" "private_subnet_2a" {
  cidr_block = var.pri_sub_2a_cidr
  availability_zone = "us-east-1b"
  vpc_id = aws_vpc.vpc_a.id
  tags = {
    Name = "private-subnet-2a"
  }
}
resource "aws_internet_gateway" "ig_a" {
  vpc_id = aws_vpc.vpc_a.id
  tags = {
    Name = "saiabhiram-ig"
  }
}
resource "aws_route_table" "public_rt_a" {
  vpc_id = aws_vpc.vpc_a.id
  route  {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.ig_a.id
    }
  tags = {
    Name = "saiabhiram-public-rt"
  }
}
resource "aws_route_table" "private_rt_a" {
  vpc_id = aws_vpc.vpc_a.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.natg_a.id
  }
  tags = {
    Name = "saiabhiram-private-rt"
  }
}
resource "aws_route_table_association" "public_rt_1a" {
  route_table_id = aws_route_table.public_rt_a.id
  subnet_id =  aws_subnet.public_subnet_1a.id
}
resource "aws_route_table_association" "public_rt_2a" {
  route_table_id = aws_route_table.public_rt_a.id
  subnet_id = aws_subnet.public_subnet_2a.id
}
resource "aws_route_table_association" "private_rt_1a" {
  route_table_id = aws_route_table.private_rt_a.id
  subnet_id = aws_subnet.private_subnet_1a.id
}
resource "aws_route_table_association" "private_rt_2a" {
  route_table_id = aws_route_table.private_rt_a.id
  subnet_id = aws_subnet.private_subnet_2a.id
}
resource "aws_eip" "nat_eip" {
  tags = {
    Name = "NAT_Gateway"
  }
}
resource "aws_nat_gateway" "natg_a" {
   subnet_id = aws_subnet.public_subnet_1a.id
   allocation_id = aws_eip.nat_eip.id
   tags = {
     Name = "Saiabhiram-NAT-2"
   }
   depends_on = [ aws_internet_gateway.ig_a ]
}