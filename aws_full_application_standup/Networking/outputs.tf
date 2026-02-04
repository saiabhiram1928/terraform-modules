output "vpc_id" {
  value = aws_vpc.vpc_a.id
  description = "VPC id"
}
output "auto_enable" {
  value = aws_subnet.public_subnet_1a.map_public_ip_on_launch
}
output "public_subnets" {
  value = [
    aws_subnet.public_subnet_1a.id,
    aws_subnet.public_subnet_2a.id
  ]
}
output "azs" {
  value = [
    aws_subnet.public_subnet_1a.availability_zone,
    aws_subnet.public_subnet_2a.availability_zone
   ]
}
output "private_subnets" {
  value = [aws_subnet.private_subnet_1a,aws_subnet.private_subnet_2a]
}