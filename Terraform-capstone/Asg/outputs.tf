output "alb_dns_name" {
  value = aws_alb.tf-alb.dns_name
}
output "ami_id" {
  value = aws_launch_template.asg_lt.image_id
}
output "alb_arn" {
  value = aws_alb.tf-alb.arn
}
output "alb_sg_id" {
  value = aws_alb.tf-alb.security_groups
}
