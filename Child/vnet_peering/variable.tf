variable "peering" {
  description = "Map of VNet Peerings (Spoke <-> Hub and Global Hub1 <-> Hub2)"
  type = map(object({
    name                         = string
    rg_key                       = string
    local_vnet_key               = string
    remote_vnet_key              = string
    allow_virtual_network_access = optional(bool, true)
    allow_forwarded_traffic      = optional(bool, true)
    allow_gateway_transit        = optional(bool, false)
    use_remote_gateways          = optional(bool, false)
  }))
}

variable "rg_names" {
  type = map(string)
}

variable "vnet_names" {
  type = map(string)
}

variable "vnet_ids" {
  type = map(string)
}
