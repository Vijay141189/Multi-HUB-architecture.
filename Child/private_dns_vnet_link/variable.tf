variable "dns_link" {
  description = "Map of Private DNS Zone to VNet links (linked to all Hub & Spoke VNets)"
  type = map(object({
    name                 = string
    rg_key               = string
    dns_key              = string
    vnet_key             = string
    registration_enabled = optional(bool, false)
    tags                 = optional(map(string), {})
  }))
}

variable "rg_names" {
  type = map(string)
}

variable "dns_zone_names" {
  type = map(string)
}

variable "vnet_ids" {
  type = map(string)
}
