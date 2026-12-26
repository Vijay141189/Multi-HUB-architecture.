variable "vm" {
  description = "Map of 3-tier Linux VMs (Web, App, DB) across Spokes"
  type = map(object({
    name               = string
    rg_key             = string
    subnet_key         = string
    private_ip_address = optional(string, null)
    size               = optional(string, "Standard_B2s")
    admin_username     = string
    os_disk_type       = optional(string, "Standard_LRS")
    image_publisher    = optional(string, "Canonical")
    image_offer        = optional(string, "0001-com-ubuntu-server-jammy")
    image_sku          = optional(string, "22_04-lts-gen2")
    image_version      = optional(string, "latest")
    tags               = optional(map(string), {})
  }))
}

variable "vm_admin_password" {
  description = "Admin password for Linux VMs (kept separate so var.vm can be used in for_each)"
  type        = string
  sensitive   = true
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
