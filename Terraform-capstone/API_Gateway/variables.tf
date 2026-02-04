variable "alb_arn" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "public_subnet_id" {
  type = list(string)
}
variable "alb_dns_name" {
  type = string
}

variable "sg_alg" {
  type = list(string)
}
