variable "fd_profile" {
  type = map(object({
    name     = string
    rg_key   = string
    sku_name = optional(string, "Premium_AzureFrontDoor")
    tags     = optional(map(string), {})
  }))
}

variable "fd_endpoint" {
  type = map(object({
    name        = string
    profile_key = string
    tags        = optional(map(string), {})
  }))
}

variable "fd_origin_group" {
  type = map(object({
    name                     = string
    profile_key              = string
    session_affinity_enabled = optional(bool, false)
    health_probe_path        = optional(string, "/")
    health_probe_protocol    = optional(string, "Http")
  }))
}

variable "fd_origin" {
  type = map(object({
    name             = string
    origin_group_key = string
    enabled          = optional(bool, true)
    pip_key          = optional(string, null)
    host_name        = optional(string, null)
    http_port        = optional(number, 80)
    https_port       = optional(number, 443)
    priority         = optional(number, 1)
    weight           = optional(number, 1000)
  }))
}

variable "fd_route" {
  type = map(object({
    name                   = string
    endpoint_key           = string
    origin_group_key       = string
    origin_keys            = list(string)
    forwarding_protocol    = optional(string, "HttpOnly")
    https_redirect_enabled = optional(bool, false)
  }))
}

variable "fd_waf" {
  type = map(object({
    name     = string
    rg_key   = string
    sku_name = optional(string, "Premium_AzureFrontDoor")
    mode     = optional(string, "Prevention")
    tags     = optional(map(string), {})
  }))
  default = {}
}

variable "fd_sec_policy" {
  type = map(object({
    name         = string
    profile_key  = string
    waf_key      = string
    endpoint_key = string
  }))
  default = {}
}

variable "rg_names" {
  type = map(string)
}

variable "pip_ip_addresses" {
  type    = map(string)
  default = {}
}
