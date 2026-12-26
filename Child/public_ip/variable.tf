variable "pip" {
  description = "Map of Public IP Addresses"
  type = map(object({
    name              = string
    rg_key            = string
    allocation_method = optional(string, "Static")
    sku               = optional(string, "Standard")
    zones             = optional(list(string), [])
    tags              = optional(map(string), {})
  }))
}

variable "rg_names" {
  type = map(string)
}

variable "rg_locations" {
  type = map(string)
}
