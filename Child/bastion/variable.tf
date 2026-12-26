variable "bastion" {
  description = "Map of Azure Bastion Hosts"
  type = map(object({
    name       = string
    rg_key     = string
    subnet_key = string
    pip_key    = string
    sku        = optional(string, "Standard")
    tags       = optional(map(string), {})
  }))
}

variable "rg_names" {
  type = map(string)
}

variable "rg_locations" {
  type = map(string)
}

variable "subnet_ids" {
  type = map(string)
}

variable "pip_ids" {
  type = map(string)
}
