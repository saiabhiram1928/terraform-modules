variable "vpc_cidr" {}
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

