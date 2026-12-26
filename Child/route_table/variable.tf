variable "udr" {
  description = "Map of Route Tables (UDRs) for Spokes and AzureFirewallSubnets"
  type = map(object({
    name                          = string
    rg_key                        = string
    bgp_route_propagation_enabled = optional(bool, false)
    tags                          = optional(map(string), {})
    routes = list(object({
      name                   = string
      address_prefix         = string
      next_hop_type          = string
      next_hop_fw_key        = optional(string, null)
      next_hop_in_ip_address = optional(string, null)
    }))
  }))
}

variable "rg_names" {
  type = map(string)
}

variable "rg_locations" {
  type = map(string)
}

variable "firewall_private_ips" {
  description = "Map of Firewall keys to private IPs from module.firewall"
  type        = map(string)
  default     = {}
}
