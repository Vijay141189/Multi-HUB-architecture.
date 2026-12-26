variable "fw_policy" {
  description = "Map of Firewall Manager common policies"
  type = map(object({
    name                     = string
    rg_key                   = string
    sku                      = optional(string, "Standard")
    threat_intelligence_mode = optional(string, "Alert")
    dns_proxy_enabled        = optional(bool, true)
    tags                     = optional(map(string), {})
  }))
}

variable "fw_rcg" {
  description = "Map of Firewall Policy Rule Collection Groups"
  type = map(object({
    name       = string
    policy_key = string
    priority   = number
    network_rule_collections = optional(list(object({
      name     = string
      priority = number
      action   = string
      rules = list(object({
        name                  = string
        protocols             = list(string)
        source_addresses      = list(string)
        destination_addresses = list(string)
        destination_ports     = list(string)
      }))
    })), [])
    application_rule_collections = optional(list(object({
      name     = string
      priority = number
      action   = string
      rules = list(object({
        name              = string
        source_addresses  = list(string)
        destination_fqdns = list(string)
        protocol_type     = string
        protocol_port     = number
      }))
    })), [])
  }))
  default = {}
}

variable "rg_names" {
  type = map(string)
}

variable "rg_locations" {
  type = map(string)
}
