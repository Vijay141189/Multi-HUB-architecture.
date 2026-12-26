variable "sa" {
  description = "Map of Storage Accounts (e.g., ASR cache, diagnostics)"
  type = map(object({
    name                     = string
    rg_key                   = string
    account_tier             = optional(string, "Standard")
    account_replication_type = optional(string, "GRS")
    tags                     = optional(map(string), {})
  }))
}

variable "rg_names" {
  type = map(string)
}

variable "rg_locations" {
  type = map(string)
}
