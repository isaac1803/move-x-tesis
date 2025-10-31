variable "subnet_private3" {
  type = object({
    id    = string
  })
}

variable "subnet_private4" {
  type = object({
    id    = string
  })
}
variable "region" {
}
#variable "instance_private_ip"{
#}
variable "vpc_name" {
  type = object({
    id    = string
  })
}
variable "instance_private_ip2"{
}