variable "vpc_id" {

}
variable "vpc_cidr" {

}
variable "alb_sg_ingress_rule" {
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))

}
variable "asg_sg_ingresss_rule" {
  type = list(object({
    from_port = number
    to_port   = number
    protocol  = string
  }))
}
variable "ami_id" {
  type = string
}
variable "iam_instance_profile" {
  type = string
}
variable "private_subnet_id" {
  type = list(string)
}
variable "desired_capacity" {
  type = number
}
variable "min_capacity" {
  type = number
}
variable "max_capacity" {
  type = number
}
variable "public_subnet_id" {
  type = list(string)
}
variable "instance_type" {
  type = string
}
