variable "vnet" {
  description = "Map of Virtual Networks (Hubs and Spokes)"
  type = map(object({
    name          = string
    rg_key        = string
    address_space = list(string)
    dns_servers   = optional(list(string), [])
    tags          = optional(map(string), {})
  }))
}

variable "rg_names" {
  description = "Map of RG keys to names from module.rg"
  type        = map(string)
}

variable "rg_locations" {
  description = "Map of RG keys to locations from module.rg"
  type        = map(string)
}
