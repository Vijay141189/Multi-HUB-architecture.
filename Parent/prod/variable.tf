variable "subscription_id" {
  description = "Azure Subscription ID (set via terraform.tfvars or ARM_SUBSCRIPTION_ID env var)"
  type        = string
  default     = null
}

variable "vm_admin_password" {
  description = "Admin password for Linux VMs (prefer TF_VAR_vm_admin_password env var in production)"
  type        = string
  sensitive   = true
}

# Governance
variable "mg_level1" {
  type = map(object({
    name         = string
    display_name = string
  }))
  default = {}
}

variable "mg_level2" {
  type = map(object({
    name          = string
    display_name  = string
    parent_mg_key = string
  }))
  default = {}
}

variable "mg_subscription_association" {
  type = map(object({
    mg_key          = string
    subscription_id = string
  }))
  default = {}
}

# Resource Groups
variable "rg" {
  type = map(object({
    name     = string
    location = string
    tags     = optional(map(string), {})
  }))
}

# Networking
variable "vnet" {
  type = map(object({
    name          = string
    rg_key        = string
    address_space = list(string)
    dns_servers   = optional(list(string), [])
    tags          = optional(map(string), {})
  }))
}

variable "subnet" {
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

variable "pip" {
  type = map(object({
    name              = string
    rg_key            = string
    allocation_method = optional(string, "Static")
    sku               = optional(string, "Standard")
    zones             = optional(list(string), [])
    tags              = optional(map(string), {})
  }))
}

variable "peering" {
  type = map(object({
    name                         = string
    rg_key                       = string
    local_vnet_key               = string
    remote_vnet_key              = string
    allow_virtual_network_access = optional(bool, true)
    allow_forwarded_traffic      = optional(bool, true)
    allow_gateway_transit        = optional(bool, false)
    use_remote_gateways          = optional(bool, false)
  }))
}

# Security & Routing
variable "nsg" {
  type = map(object({
    name   = string
    rg_key = string
    tags   = optional(map(string), {})
    rules = optional(list(object({
      name                         = string
      priority                     = number
      direction                    = string
      access                       = string
      protocol                     = string
      source_port_range            = optional(string, "*")
      destination_port_range       = optional(string, null)
      destination_port_ranges      = optional(list(string), null)
      source_address_prefix        = optional(string, null)
      source_address_prefixes      = optional(list(string), null)
      destination_address_prefix   = optional(string, null)
      destination_address_prefixes = optional(list(string), null)
    })), [])
  }))
}

variable "nsg_assoc" {
  type = map(object({
    subnet_key = string
    nsg_key    = string
  }))
}

variable "udr" {
  type = map(object({
    name                          = string
    rg_key                        = string
    bgp_route_propagation_enabled = optional(bool, false)
    tags                          = optional(map(string), {})
    routes = list(object({
      name                   = string
      address_prefix         = string
      next_hop_type          = string
      next_hop_fw_key        = optional(string, null)
      next_hop_in_ip_address = optional(string, null)
    }))
  }))
}

variable "udr_assoc" {
  type = map(object({
    subnet_key = string
    udr_key    = string
  }))
}

# Firewall Manager Policy & Firewalls
variable "fw_policy" {
  type = map(object({
    name                     = string
    rg_key                   = string
    sku                      = optional(string, "Standard")
    threat_intelligence_mode = optional(string, "Alert")
    dns_proxy_enabled        = optional(bool, true)
    tags                     = optional(map(string), {})
  }))
}

variable "fw_rcg" {
  type = map(object({
    name       = string
    policy_key = string
    priority   = number
    network_rule_collections = optional(list(object({
      name     = string
      priority = number
      action   = string
      rules = list(object({
        name                  = string
        protocols             = list(string)
        source_addresses      = list(string)
        destination_addresses = list(string)
        destination_ports     = list(string)
      }))
    })), [])
    application_rule_collections = optional(list(object({
      name     = string
      priority = number
      action   = string
      rules = list(object({
        name              = string
        source_addresses  = list(string)
        destination_fqdns = list(string)
        protocol_type     = string
        protocol_port     = number
      }))
    })), [])
  }))
  default = {}
}

variable "fw" {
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

# Bastion & VPN Gateway
variable "bastion" {
  type = map(object({
    name       = string
    rg_key     = string
    subnet_key = string
    pip_key    = string
    sku        = optional(string, "Standard")
    tags       = optional(map(string), {})
  }))
}

variable "vpn_gw" {
  type = map(object({
    name          = string
    rg_key        = string
    subnet_key    = string
    pip_key       = string
    type          = optional(string, "Vpn")
    vpn_type      = optional(string, "RouteBased")
    active_active = optional(bool, false)
    bgp_enabled   = optional(bool, false)
    sku           = optional(string, "VpnGw1")
    generation    = optional(string, "Generation1")
    tags          = optional(map(string), {})
  }))
}

# Private DNS
variable "dns" {
  type = map(object({
    name   = string
    rg_key = string
    tags   = optional(map(string), {})
  }))
}

variable "dns_link" {
  type = map(object({
    name                 = string
    rg_key               = string
    dns_key              = string
    vnet_key             = string
    registration_enabled = optional(bool, false)
    tags                 = optional(map(string), {})
  }))
}

# Key Vault
variable "kv" {
  type = map(object({
    name                          = string
    rg_key                        = string
    sku_name                      = optional(string, "standard")
    soft_delete_retention_days    = optional(number, 7)
    purge_protection_enabled      = optional(bool, true)
    enable_rbac_authorization     = optional(bool, true)
    public_network_access_enabled = optional(bool, true)
    tags                          = optional(map(string), {})
  }))
}

# WAF & Application Gateway
variable "waf" {
  type = map(object({
    name          = string
    rg_key        = string
    mode          = optional(string, "Prevention")
    owasp_version = optional(string, "3.2")
    tags          = optional(map(string), {})
  }))
}

variable "appgw" {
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

# Front Door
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

# Compute (3-tier VMs)
variable "vm" {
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

# Storage Account (ASR staging cache)
variable "sa" {
  type = map(object({
    name                     = string
    rg_key                   = string
    account_tier             = optional(string, "Standard")
    account_replication_type = optional(string, "GRS")
    tags                     = optional(map(string), {})
  }))
}

# Monitoring
variable "law" {
  type = map(object({
    name              = string
    rg_key            = string
    sku               = optional(string, "PerGB2018")
    retention_in_days = optional(number, 30)
    tags              = optional(map(string), {})
  }))
}

variable "action_group" {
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

# Disaster Recovery (Backup + Azure Site Recovery)
variable "rsv" {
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
