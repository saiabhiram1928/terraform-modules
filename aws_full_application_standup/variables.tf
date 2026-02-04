variable "max_capacity" {
  type = number
}
variable "min_capacity" {
  type = number
}
variable "desired_capacity" {
  type = number
}
variable "alb_sg_ingress_rule" {
  type = list(object({
    from_port = number
    to_port = number
    protocol = string
    cidr_blocks = list(string)
  }))
}
variable "asg_sg_ingresss_rule" {
  type = list(object({
    from_port = number
    to_port = number
    protocol = string
  }))
}