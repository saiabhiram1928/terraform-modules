terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
provider "aws" {
  region = "us-east-1"
  default_tags {
    tags = {
      Name        = "saiabhiram"
      Environment = "test"
      Project     = "capstone"
    }
  }
}
module "networking" {
  source         = "./Network"
  private_subnet = var.private_subnet
  public_subnet  = var.public_subnet
  vpc_cidr       = var.vpc_cidr
}
module "iam" {
  source         = "./IAM"
  log_group_name = "/terraform/httpd_log"
  aws_region     = "us-east-1"
  name           = "saiabhiram"
  firehose_arn   = module.s3.firehose_arn
  s3_bucket_arn  = module.s3.s3_bucket_arn
}
module "asg" {
  source               = "./Asg"
  desired_capacity     = var.desired_capacity
  max_capacity         = var.max_capacity
  min_capacity         = var.min_capacity
  iam_instance_profile = module.iam.instanc_profile_name
  public_subnet_id     = module.networking.public_subnet
  private_subnet_id    = module.networking.private_subnet
  vpc_cidr             = var.vpc_cidr
  vpc_id               = module.networking.vpc_id
  ami_id               = var.ami_id
  alb_sg_ingress_rule  = var.alb_sg_ingress_rule
  asg_sg_ingresss_rule = var.asg_sg_ingresss_rule
  instance_type        = var.instance_type
}
module "s3" {
  source              = "./S3"
  log_group_name      = var.log_group_name
  cloudwatch_role_arn = module.iam.cloudwatch_role_arn
  project             = "capstone"
  name                = "saiabhiram"
  firehose_role_arn   = module.iam.firehose_role_arn
}
module "api_gateway" {
  source           = "./API_Gateway"
  public_subnet_id = module.networking.public_subnet
  alb_dns_name     = module.asg.alb_dns_name
  vpc_id           = module.networking.vpc_id
  alb_arn          = module.asg.alb_arn
  sg_alg           = module.asg.alb_sg_id
}
output "vpc_id" {
  value = module.networking.vpc_id
}
output "alb_dns_name" {
  value = module.asg.alb_dns_name
}
output "instanc_profile_name" {
  value = module.iam.instanc_profile_name
}
output "public_subnet_id" {
  value = module.networking.public_subnet
}
output "private_subnet_id" {
  value = module.networking.private_subnet
}
output "s3_bucket_arn" {
  value = module.s3.s3_bucket_arn
}
output "firehose_arn" {
  value = module.s3.firehose_arn
}
output "ami_id" {
  value = module.asg.ami_id
}
output "api_gateway_url" {
  value = module.api_gateway.api_gateway_url
}

