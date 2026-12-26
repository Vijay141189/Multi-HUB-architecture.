variable "waf" {
  description = "Map of WAF Policies for Application Gateways"
  type = map(object({
    name          = string
    rg_key        = string
    mode          = optional(string, "Prevention")
    owasp_version = optional(string, "3.2")
    tags          = optional(map(string), {})
  }))
}

variable "rg_names" {
  type = map(string)
}

variable "rg_locations" {
  type = map(string)
}
