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

}
locals {
  ami           = "ami-06b21ccaeff8cd686"
  instance_type = "t2.micro"
}
module "network" {
  source          = "./Networking"
  main_cidr       = "10.0.0.0/24"
  pub_sub_1a_cidr = "10.0.0.0/26"
  pub_sub_2a_cidr = "10.0.0.64/26"
  pri_sub_1a_cidr = "10.0.0.128/26"
  pri_sub_2a_cidr = "10.0.0.192/26"
}
module "compute" {
  source               = "./Compute"
  vpc_id               = module.network.vpc_id
  public_subnets       = module.network.public_subnets
  max_capacity         = var.max_capacity
  min_capacity         = var.min_capacity
  desired_capacity     = var.desired_capacity
  instance_type        = local.instance_type
  ami                  = local.ami
  azs                  = module.network.azs
  alb_sg_ingress_rule  = var.alb_sg_ingress_rule
  asg_sg_ingresss_rule = var.asg_sg_ingresss_rule
}
output "vpc_id" {
  value = module.network.vpc_id
}
output "public_ip" {
  value = module.network.auto_enable
}
output "public_subnets" {
  value = module.network.public_subnets
}
output "availability_zones" {
  value = module.network.azs
}
