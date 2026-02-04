data "aws_caller_identity" "current" {

}
resource "aws_s3_bucket" "mybucket" {
  bucket = "${var.name}-bucket-${data.aws_caller_identity.current.account_id}"
  tags = {
    resource_name = "cloudwatch-logs-terraform"
  }
}
resource "aws_s3_bucket_versioning" "mybucket_Version" {
  bucket = aws_s3_bucket.mybucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

data "aws_cloudwatch_log_group" "log_group" {
  name = var.log_group_name
}
resource "aws_cloudwatch_log_subscription_filter" "to_s3" {
  name            = "${var.name}-logs-to-s3"
  log_group_name  = data.aws_cloudwatch_log_group.log_group.name
  filter_pattern  = ""
  destination_arn = aws_kinesis_firehose_delivery_stream.cloudwatch_to_s3.arn
  role_arn        = var.cloudwatch_role_arn
  depends_on      = [aws_s3_bucket.mybucket, aws_kinesis_firehose_delivery_stream.cloudwatch_to_s3]
}
resource "aws_s3_bucket_server_side_encryption_configuration" "logs_encrpytion" {
  bucket = aws_s3_bucket.mybucket.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
resource "aws_kinesis_firehose_delivery_stream" "cloudwatch_to_s3" {
  name        = "${var.name}-cloudwatch-to-s3"
  destination = "extended_s3"

  extended_s3_configuration {
    role_arn            = var.firehose_role_arn
    bucket_arn          = aws_s3_bucket.mybucket.arn
    prefix              = "cloudwatch-logs/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/"
    error_output_prefix = "errors/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/!{firehose:error-output-type}/"
    buffering_size      = 5
    buffering_interval  = 300
    compression_format  = "GZIP"
  }
  
  tags = {
    resource_name = "terraform-s3-cloudwatch"
  }
}
resource "aws_s3_bucket_lifecycle_configuration" "logs_life_cycle_config" {
  bucket = aws_s3_bucket.mybucket.id
  rule {
    id     = "log_lifecycle"
    status = "Enabled"
    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }
    transition {
      days          = 60
      storage_class = "GLACIER"
    }
    expiration {
      days = 90
    }
  }
}
resource "aws_s3_bucket_public_access_block" "logs_bucket_public_access_block" {
  bucket = aws_s3_bucket.mybucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
