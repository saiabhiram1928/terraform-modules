{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "Stmt1730191288271",
            "Action": [
                "s3:GetObject",
                "s3:ListBucket",
                "s3:PutObject"
            ],
            "Effect": "Allow",
            "Resource": "${s3_bucket_arn}/*"
        }
    ]
}