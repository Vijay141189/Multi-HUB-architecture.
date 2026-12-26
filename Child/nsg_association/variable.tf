variable "nsg_assoc" {
  description = "Map of Subnet to NSG associations"
  type = map(object({
    subnet_key = string
    nsg_key    = string
  }))
}

variable "subnet_ids" {
  type = map(string)
}

variable "nsg_ids" {
  type = map(string)
}
