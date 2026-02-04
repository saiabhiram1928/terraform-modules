resource "aws_vpc" "vpc" {
  cidr_block = var.vpc_cidr
  tags = {
    resource_name = "tf-vpc"
  }
}
resource "aws_subnet" "public_subnet" {
  count                   = length(var.public_subnet)
  cidr_block              = var.public_subnet[count.index].cidr_block
  availability_zone       = var.public_subnet[count.index].availability_zone
  vpc_id                  = aws_vpc.vpc.id
  map_public_ip_on_launch = var.public_subnet[count.index].map_public_ip_on_launch
  tags = {
    resource_name = "public-subnets-${count.index}"
  }
}

resource "aws_subnet" "private_subnet" {
  count             = length(var.private_subnet)
  cidr_block        = var.private_subnet[count.index].cidr_block
  availability_zone = var.private_subnet[count.index].availability_zone
  vpc_id            = aws_vpc.vpc.id
  tags = {
    resource_name = "private_subnet-${count.index}"
  }
}
resource "aws_internet_gateway" "ig" {
  vpc_id = aws_vpc.vpc.id
  tags = {
    resource_name = "Internet gateway"
  }
}
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.ig.id
  }
  tags = {
    resource_name = "public_route_table"
  }
}
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.nat.id
  }
  tags = {
    resource_name = "private_route_table"
  }
}

resource "aws_route_table_association" "public_rt_association" {
  count          = length(aws_subnet.public_subnet)
  subnet_id      = aws_subnet.public_subnet[count.index].id
  route_table_id = aws_route_table.public_rt.id
}
resource "aws_route_table_association" "private_rt_association" {
  count          = length(aws_subnet.private_subnet)
  subnet_id      = aws_subnet.private_subnet[count.index].id
  route_table_id = aws_route_table.private_rt.id
}
locals {
  public_subnet_us_east_1a = [
    for subnet in aws_subnet.public_subnet :
    subnet if subnet.availability_zone == "us-east-1a"
  ][0]
}
resource "aws_eip" "nat_eip" {
  tags = {
    resource_name = "NAT Gateway"
  }
}

resource "aws_nat_gateway" "nat" {
  subnet_id     = local.public_subnet_us_east_1a.id
  allocation_id = aws_eip.nat_eip.id
  depends_on    = [aws_internet_gateway.ig]
  tags = {
    resource_name = "NAT Gateway"
  }
}
