variable "kv" {
  description = "Map of Azure Key Vaults (one per Spoke)"
  type = map(object({
    name                          = string
    rg_key                        = string
    sku_name                      = optional(string, "standard")
    soft_delete_retention_days    = optional(number, 7)
    purge_protection_enabled      = optional(bool, true)
    enable_rbac_authorization     = optional(bool, true)
    public_network_access_enabled = optional(bool, true)
    tags                          = optional(map(string), {})
  }))
}

variable "rg_names" {
  type = map(string)
}

variable "rg_locations" {
  type = map(string)
}
