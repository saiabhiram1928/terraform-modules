variable "main_cidr" {
  type = string
  description = "CIDR block for vpc"
}
variable "pub_sub_1a_cidr" {
  type = string
  description = "CIDR block for public subnet 1"
}
variable "pub_sub_2a_cidr" {
  type = string
  description = "CIDR block of public subnet 2"
}
variable "pri_sub_1a_cidr" {
  type = string
  description = "CIDR block for private subnet 1"
}
variable "pri_sub_2a_cidr" {
  type = string
  description = "CIDR block for private subnet 2"
}

