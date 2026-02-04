output "vpc_id" {
  description = "VPC id"
  value       = aws_vpc.vpc.id
}
output "private_subnet" {
  value = [for subnet in aws_subnet.private_subnet : subnet.id]
}
output "public_subnet" {
  value = [for subnet in aws_subnet.public_subnet : subnet.id]
}
