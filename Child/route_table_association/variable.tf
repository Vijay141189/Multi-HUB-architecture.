variable "udr_assoc" {
  description = "Map of Subnet to Route Table (UDR) associations"
  type = map(object({
    subnet_key = string
    udr_key    = string
  }))
}

variable "subnet_ids" {
  type = map(string)
}

variable "udr_ids" {
  type = map(string)
}
