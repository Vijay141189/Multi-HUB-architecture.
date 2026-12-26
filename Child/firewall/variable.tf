variable "fw" {
  description = "Map of Azure Firewalls (Hub 1 and Hub 2)"
  type = map(object({
    name       = string
    rg_key     = string
    subnet_key = string
    pip_key    = string
    policy_key = string
    sku_name   = optional(string, "AZFW_VNet")
    sku_tier   = optional(string, "Standard")
    zones      = optional(list(string), [])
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

variable "fw_policy_ids" {
  type = map(string)
}
