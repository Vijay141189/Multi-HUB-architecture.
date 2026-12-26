variable "rsv" {
  description = "Map of Recovery Services Vaults (GeoRedundant, Cross-Region Restore enabled)"
  type = map(object({
    name                         = string
    rg_key                       = string
    sku                          = optional(string, "Standard")
    storage_mode_type            = optional(string, "GeoRedundant")
    cross_region_restore_enabled = optional(bool, true)
    soft_delete_enabled          = optional(bool, true)
    tags                         = optional(map(string), {})
  }))
}

variable "backup_policy_vm" {
  type = map(object({
    name                   = string
    rg_key                 = string
    rsv_key                = string
    timezone               = optional(string, "India Standard Time")
    frequency              = optional(string, "Daily")
    time                   = optional(string, "23:00")
    daily_retention_days   = optional(number, 30)
    weekly_retention_weeks = optional(number, 12)
  }))
  default = {}
}

variable "backup_protected_vm" {
  type = map(object({
    rg_key     = string
    rsv_key    = string
    vm_key     = string
    policy_key = string
  }))
  default = {}
}

variable "asr_fabric" {
  type = map(object({
    name     = string
    rg_key   = string
    rsv_key  = string
    location = string
  }))
  default = {}
}

variable "asr_container" {
  type = map(object({
    name       = string
    rg_key     = string
    rsv_key    = string
    fabric_key = string
  }))
  default = {}
}

variable "asr_policy" {
  type = map(object({
    name                                = string
    rg_key                              = string
    rsv_key                             = string
    recovery_point_retention_in_minutes = optional(number, 1440)
    app_consistent_snapshot_minutes     = optional(number, 240)
  }))
  default = {}
}

variable "asr_container_mapping" {
  type = map(object({
    name                 = string
    rg_key               = string
    rsv_key              = string
    source_fabric_key    = string
    source_container_key = string
    target_container_key = string
    policy_key           = string
  }))
  default = {}
}

variable "asr_network_mapping" {
  type = map(object({
    name              = string
    rg_key            = string
    rsv_key           = string
    source_fabric_key = string
    target_fabric_key = string
    source_vnet_key   = string
    target_vnet_key   = string
  }))
  default = {}
}

variable "asr_replicated_vm" {
  type = map(object({
    name                 = string
    rg_key               = string
    rsv_key              = string
    source_fabric_key    = string
    target_fabric_key    = string
    source_container_key = string
    target_container_key = string
    policy_key           = string
    vm_key               = string
    source_rg_key        = string
    os_disk_name         = string
    staging_sa_key       = string
    target_rg_key        = string
    target_vnet_key      = string
    target_subnet_key    = string
    target_disk_type     = optional(string, "Standard_LRS")
  }))
  default = {}
}

variable "rg_names" {
  type = map(string)
}

variable "rg_locations" {
  type = map(string)
}

variable "rg_ids" {
  type    = map(string)
  default = {}
}

variable "vnet_ids" {
  type    = map(string)
  default = {}
}

variable "subnet_names" {
  type    = map(string)
  default = {}
}

variable "vm_ids" {
  type    = map(string)
  default = {}
}

variable "nic_ids" {
  type    = map(string)
  default = {}
}

variable "sa_ids" {
  type    = map(string)
  default = {}
}
