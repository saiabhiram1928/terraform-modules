resource "aws_iam_role" "ec2_role" {
  name = "${var.name}-tf-ec2-cloudwatch"
  assume_role_policy = jsonencode({
    Version : "2012-10-17",
    Statement : [
      {
        Effect : "Allow",
        Principal : {
          "Service" : "ec2.amazonaws.com"
        },
        Action : "sts:AssumeRole"
      }
    ]
  })
  tags = {
    resource_name = "ec2_role"
  }
}
data "aws_caller_identity" "current" {

}
resource "aws_iam_role_policy" "ec2_cloudwatch" {
  role = aws_iam_role.ec2_role.id
  name = "ec2_role_cloudwatch"
  policy = templatefile("${path.module}/Policies/ec2_cloudwatch.tpl", {
    aws_region     = var.aws_region,
    account_id     = data.aws_caller_identity.current.account_id,
    log_group_name = var.log_group_name
  })
}
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.name}-ec2-cloudwatch-profile"
  role = aws_iam_role.ec2_role.id
}
resource "aws_iam_role" "cloudwatch_role" {
  name = "${var.name}-cloudwatch-s3-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "logs.${var.aws_region}.amazonaws.com"
        }
      }
    ]
  })
  tags = {
    resource_name = "cloudwatch_role"
  }
}
resource "aws_iam_role_policy" "cloudwatch-s3" {
  name = "cloudwatch_role_s3"
  role = aws_iam_role.cloudwatch_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "firehose:PutRecord",
          "firehose:PutRecordBatch"
        ]
        Resource = [var.firehose_arn]
      }
    ]
  })
}

resource "aws_iam_role" "firehose_role" {
  name = "${var.name}-firehose-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "firehose.amazonaws.com"
      }
    }]
  })

  tags = {
    resource_name = "Firehouse Role"
  }
}

resource "aws_iam_role_policy" "firehose_policy" {
  name = "${var.name}-firehose-policy"
  role = aws_iam_role.firehose_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:AbortMultipartUpload",
          "s3:GetBucketLocation",
          "s3:GetObject",
          "s3:ListBucket",
          "s3:ListBucketMultipartUploads",
          "s3:PutObject"
        ]
        Resource = [
          var.s3_bucket_arn,
          "${var.s3_bucket_arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "logs:PutLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}
