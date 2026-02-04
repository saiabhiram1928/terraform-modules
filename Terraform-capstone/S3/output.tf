output "s3_bucket_arn" {
  value = aws_s3_bucket.mybucket.arn
}
output "firehose_arn" {
  value = aws_kinesis_firehose_delivery_stream.cloudwatch_to_s3.arn
}
