variable "instance_name" {
  type = string
}

variable "image_id" {
  type = string
}

variable "flavor_id" {
  type = string
}

variable "key_pair" {
  type = string
}

variable "network_id" {
  type = string
}

variable "fixed_ip" {
  type = string
}

variable "security_groups" {
  type = list(string)
}
