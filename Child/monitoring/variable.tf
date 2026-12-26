variable "law" {
  description = "Map of Log Analytics Workspaces (Central India + South India)"
  type = map(object({
    name              = string
    rg_key            = string
    sku               = optional(string, "PerGB2018")
    retention_in_days = optional(number, 30)
    tags              = optional(map(string), {})
  }))
}

variable "action_group" {
  description = "Map of Azure Monitor Action Groups"
  type = map(object({
    name       = string
    rg_key     = string
    short_name = string
    email_receivers = list(object({
      name          = string
      email_address = string
    }))
    tags = optional(map(string), {})
  }))
  default = {}
}

variable "diag_setting" {
  description = "Map of Diagnostic Settings sending logs/metrics to Log Analytics"
  type = map(object({
    name                = string
    target_key          = string
    law_key             = string
    log_categories      = optional(list(string), [])
    log_category_groups = optional(list(string), ["allLogs"])
    metric_categories   = optional(list(string), ["AllMetrics"])
  }))
  default = {}
}

variable "metric_alert" {
  description = "Map of Metric Alerts (Firewall, AppGW, VMs, etc.)"
  type = map(object({
    name             = string
    rg_key           = string
    target_key       = string
    description      = optional(string, "")
    severity         = optional(number, 2)
    frequency        = optional(string, "PT5M")
    window_size      = optional(string, "PT15M")
    metric_namespace = string
    metric_name      = string
    aggregation      = string
    operator         = string
    threshold        = number
    action_group_key = string
    tags             = optional(map(string), {})
  }))
  default = {}
}

variable "activity_alert" {
  description = "Map of Activity Log Alerts (Service Health / Resource deletion)"
  type = map(object({
    name             = string
    rg_key           = string
    location         = optional(string, "global")
    scope_rg_key     = string
    description      = optional(string, "")
    category         = string
    operation_name   = optional(string, null)
    action_group_key = string
    tags             = optional(map(string), {})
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

variable "target_resource_ids" {
  description = "Combined map of monitorable resource IDs (fw, appgw, kv, vm, vpn_gw, bastion, fd)"
  type        = map(string)
  default     = {}
}
