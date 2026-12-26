variable "nsg" {
  description = "Map of Network Security Groups and their rules"
  type = map(object({
    name   = string
    rg_key = string
    tags   = optional(map(string), {})
    rules = optional(list(object({
      name                         = string
      priority                     = number
      direction                    = string
      access                       = string
      protocol                     = string
      source_port_range            = optional(string, "*")
      destination_port_range       = optional(string, null)
      destination_port_ranges      = optional(list(string), null)
      source_address_prefix        = optional(string, null)
      source_address_prefixes      = optional(list(string), null)
      destination_address_prefix   = optional(string, null)
      destination_address_prefixes = optional(list(string), null)
    })), [])
  }))
}

variable "rg_names" {
  type = map(string)
}

variable "rg_locations" {
  type = map(string)
}
