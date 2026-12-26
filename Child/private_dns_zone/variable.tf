variable "dns" {
  description = "Map of Private DNS Zones"
  type = map(object({
    name   = string
    rg_key = string
    tags   = optional(map(string), {})
  }))
}

variable "rg_names" {
  type = map(string)
}
