output "instanc_profile_name" {
  value = aws_iam_instance_profile.ec2_profile.name
}
output "cloudwatch_role_arn" {
  value = aws_iam_role.cloudwatch_role.arn
}
output "firehose_role_arn" {
  value = aws_iam_role.firehose_role.arn
}
