variable "subnet" {
  description = "Map of Subnets across Hub and Spoke VNets"
  type = map(object({
    name                              = string
    rg_key                            = string
    vnet_key                          = string
    address_prefixes                  = list(string)
    service_endpoints                 = optional(list(string), [])
    private_endpoint_network_policies = optional(string, "Disabled")
    delegation = optional(object({
      name         = string
      service_name = string
      actions      = list(string)
    }), null)
  }))
}

variable "rg_names" {
  type = map(string)
}

variable "vnet_names" {
  type = map(string)
}
