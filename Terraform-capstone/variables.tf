variable "vpc_cidr" {
  type = string
}
variable "public_subnet" {
  type = list(object({
    cidr_block              = string
    availability_zone       = string
    map_public_ip_on_launch = bool
  }))
}
variable "private_subnet" {
  type = list(object({
    cidr_block        = string
    availability_zone = string
  }))
}
variable "ami_id" {
  type = string
}
variable "desired_capacity" {
  type = number
}
variable "max_capacity" {
  type = number
}
variable "min_capacity" {
  type = number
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
variable "instance_type" {
  type = string

}
variable "log_group_name" {
  type = string
}

