variable "vpn_gw" {
  description = "Map of Virtual Network VPN Gateways"
  type = map(object({
    name          = string
    rg_key        = string
    subnet_key    = string
    pip_key       = string
    type          = optional(string, "Vpn")
    vpn_type      = optional(string, "RouteBased")
    active_active = optional(bool, false)
    bgp_enabled   = optional(bool, false)
    sku           = optional(string, "VpnGw1")
    generation    = optional(string, "Generation1")
    tags          = optional(map(string), {})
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
