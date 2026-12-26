variable "appgw" {
  description = "Map of Application Gateways with WAF_v2"
  type = map(object({
    name                 = string
    rg_key               = string
    subnet_key           = string
    pip_key              = string
    waf_key              = string
    sku_name             = optional(string, "WAF_v2")
    sku_tier             = optional(string, "WAF_v2")
    capacity             = optional(number, 2)
    backend_vm_keys      = optional(list(string), [])
    backend_ip_addresses = optional(list(string), [])
    tags                 = optional(map(string), {})
  }))
}

variable "vm_private_ips" {
  type    = map(string)
  default = {}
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

variable "waf_ids" {
  type = map(string)
}
