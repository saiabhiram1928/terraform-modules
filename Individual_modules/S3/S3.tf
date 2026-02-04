provider "aws" {
  region = "us-east-1"  
}
provider "aws" {
  region = "us-west-1"
}

resource "aws_s3_bucket" "this_new_bucket" {
  bucket = "saiabhiram-terraform-b2"
  tags = {
    Name = "First-bukcet"
  }
}
resource "aws_s3_bucket_versioning" "this_new_bucket" {
  bucket = aws_s3_bucket.this_new_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}
resource "aws_s3_bucket_logging" "this_new_bucket" {
 bucket = aws_s3_bucket.this_new_bucket.id
 target_bucket = aws_s3_bucket.this_new_bucket.id
 target_prefix = "logs/"    
}

