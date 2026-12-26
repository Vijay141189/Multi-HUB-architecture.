# ==============================================================================
# Provider / Secrets
# NOTE: Do NOT commit real passwords in git! Override via:
#   $env:TF_VAR_vm_admin_password = "YourStrongPassword@123"
#   $env:ARM_SUBSCRIPTION_ID      = "00000000-0000-0000-0000-000000000000"
# ==============================================================================
subscription_id   = null
vm_admin_password = "ChangeMe@Strong123!"

# ==============================================================================
# 1. Governance: Management Groups
# ==============================================================================
mg_level1 = {
  platform = {
    name         = "mg-platform"
    display_name = "Platform MG"
  }
  landing_zones = {
    name         = "mg-landing-zones"
    display_name = "Landing Zones MG"
  }
  sandbox = {
    name         = "mg-sandbox"
    display_name = "Sandbox MG"
  }
}

mg_level2 = {
  corp = {
    name          = "mg-corp"
    display_name  = "Corp MG (Internal Apps)"
    parent_mg_key = "landing_zones"
  }
  online = {
    name          = "mg-online"
    display_name  = "Online MG (Internet Apps)"
    parent_mg_key = "landing_zones"
  }
}

# Uncomment and replace GUIDs when associating real subscriptions:
# mg_subscription_association = {
#   identity     = { mg_key = "platform", subscription_id = "00000000-0000-0000-0000-000000000001" }
#   connectivity = { mg_key = "platform", subscription_id = "00000000-0000-0000-0000-000000000002" }
#   management   = { mg_key = "platform", subscription_id = "00000000-0000-0000-0000-000000000003" }
#   app1_prod    = { mg_key = "online",   subscription_id = "00000000-0000-0000-0000-000000000004" }
#   app1_dev     = { mg_key = "corp",     subscription_id = "00000000-0000-0000-0000-000000000005" }
#   app1_dr      = { mg_key = "online",   subscription_id = "00000000-0000-0000-0000-000000000006" }
#   app2_prod    = { mg_key = "corp",     subscription_id = "00000000-0000-0000-0000-000000000007" }
# }
mg_subscription_association = {}

# ==============================================================================
# 2. Resource Groups
# ==============================================================================
rg = {
  rg_hub1 = {
    name     = "rg-hub1-centralindia"
    location = "Central India"
    tags     = { env = "shared", role = "connectivity-hub1" }
  }
  rg_hub2 = {
    name     = "rg-hub2-southindia"
    location = "South India"
    tags     = { env = "shared", role = "connectivity-hub2" }
  }
  rg_dns = {
    name     = "rg-private-dns-global"
    location = "Central India"
    tags     = { env = "shared", role = "dns" }
  }
  rg_fw_manager = {
    name     = "rg-firewall-manager"
    location = "Central India"
    tags     = { env = "shared", role = "firewall-policy" }
  }
  rg_frontdoor = {
    name     = "rg-frontdoor-app1"
    location = "Central India"
    tags     = { env = "prod", role = "global-ingress" }
  }
  rg_app1_prod = {
    name     = "rg-app1-prod-ci"
    location = "Central India"
    tags     = { env = "prod", app = "app1", region = "primary" }
  }
  rg_app1_dev = {
    name     = "rg-app1-dev-ci"
    location = "Central India"
    tags     = { env = "dev", app = "app1", region = "primary" }
  }
  rg_app1_dr = {
    name     = "rg-app1-dr-si"
    location = "South India"
    tags     = { env = "dr", app = "app1", region = "secondary" }
  }
  rg_app2_prod = {
    name     = "rg-app2-prod-si"
    location = "South India"
    tags     = { env = "prod", app = "app2", region = "secondary" }
  }
  rg_mgmt_ci = {
    name     = "rg-mgmt-monitoring-ci"
    location = "Central India"
    tags     = { env = "mgmt", role = "monitoring" }
  }
  rg_mgmt_si = {
    name     = "rg-mgmt-dr-si"
    location = "South India"
    tags     = { env = "mgmt", role = "monitoring-dr" }
  }
}

# ==============================================================================
# 3. Virtual Networks (Non-overlapping CIDRs matching diagram)
# ==============================================================================
vnet = {
  hub1 = {
    name          = "vnet-hub1-ci"
    rg_key        = "rg_hub1"
    address_space = ["10.0.0.0/16"]
    tags          = { role = "hub1" }
  }
  hub2 = {
    name          = "vnet-hub2-si"
    rg_key        = "rg_hub2"
    address_space = ["10.100.0.0/16"]
    tags          = { role = "hub2" }
  }
  app1_prod = {
    name          = "vnet-app1-prod-ci"
    rg_key        = "rg_app1_prod"
    address_space = ["10.1.0.0/16"]
    tags          = { role = "spoke", app = "app1", env = "prod" }
  }
  app1_dev = {
    name          = "vnet-app1-dev-ci"
    rg_key        = "rg_app1_dev"
    address_space = ["10.2.0.0/16"]
    tags          = { role = "spoke", app = "app1", env = "dev" }
  }
  app1_dr = {
    name          = "vnet-app1-dr-si"
    rg_key        = "rg_app1_dr"
    address_space = ["10.101.0.0/16"]
    tags          = { role = "spoke", app = "app1", env = "dr" }
  }
  app2_prod = {
    name          = "vnet-app2-prod-si"
    rg_key        = "rg_app2_prod"
    address_space = ["10.102.0.0/16"]
    tags          = { role = "spoke", app = "app2", env = "prod" }
  }
}

# ==============================================================================
# 4. Subnets
# ==============================================================================
subnet = {
  # Hub 1 (Central India - 10.0.0.0/16)
  hub1_fw = {
    name             = "AzureFirewallSubnet"
    rg_key           = "rg_hub1"
    vnet_key         = "hub1"
    address_prefixes = ["10.0.1.0/26"]
  }
  hub1_bastion = {
    name             = "AzureBastionSubnet"
    rg_key           = "rg_hub1"
    vnet_key         = "hub1"
    address_prefixes = ["10.0.2.0/26"]
  }
  hub1_gw = {
    name             = "GatewaySubnet"
    rg_key           = "rg_hub1"
    vnet_key         = "hub1"
    address_prefixes = ["10.0.3.0/27"]
  }

  # Hub 2 (South India - 10.100.0.0/16)
  hub2_fw = {
    name             = "AzureFirewallSubnet"
    rg_key           = "rg_hub2"
    vnet_key         = "hub2"
    address_prefixes = ["10.100.1.0/26"]
  }
  hub2_bastion = {
    name             = "AzureBastionSubnet"
    rg_key           = "rg_hub2"
    vnet_key         = "hub2"
    address_prefixes = ["10.100.2.0/26"]
  }
  hub2_gw = {
    name             = "GatewaySubnet"
    rg_key           = "rg_hub2"
    vnet_key         = "hub2"
    address_prefixes = ["10.100.3.0/27"]
  }

  # Spoke: App1-Prod (10.1.0.0/16)
  app1_prod_appgw = { name = "snet-appgw", rg_key = "rg_app1_prod", vnet_key = "app1_prod", address_prefixes = ["10.1.1.0/24"] }
  app1_prod_web   = { name = "snet-web", rg_key = "rg_app1_prod", vnet_key = "app1_prod", address_prefixes = ["10.1.2.0/24"] }
  app1_prod_app   = { name = "snet-app", rg_key = "rg_app1_prod", vnet_key = "app1_prod", address_prefixes = ["10.1.3.0/24"] }
  app1_prod_db    = { name = "snet-db", rg_key = "rg_app1_prod", vnet_key = "app1_prod", address_prefixes = ["10.1.4.0/24"] }

  # Spoke: App1-Dev (10.2.0.0/16)
  app1_dev_appgw = { name = "snet-appgw", rg_key = "rg_app1_dev", vnet_key = "app1_dev", address_prefixes = ["10.2.1.0/24"] }
  app1_dev_web   = { name = "snet-web", rg_key = "rg_app1_dev", vnet_key = "app1_dev", address_prefixes = ["10.2.2.0/24"] }
  app1_dev_app   = { name = "snet-app", rg_key = "rg_app1_dev", vnet_key = "app1_dev", address_prefixes = ["10.2.3.0/24"] }
  app1_dev_db    = { name = "snet-db", rg_key = "rg_app1_dev", vnet_key = "app1_dev", address_prefixes = ["10.2.4.0/24"] }

  # Spoke: App1-DR (10.101.0.0/16)
  app1_dr_appgw = { name = "snet-appgw", rg_key = "rg_app1_dr", vnet_key = "app1_dr", address_prefixes = ["10.101.1.0/24"] }
  app1_dr_web   = { name = "snet-web", rg_key = "rg_app1_dr", vnet_key = "app1_dr", address_prefixes = ["10.101.2.0/24"] }
  app1_dr_app   = { name = "snet-app", rg_key = "rg_app1_dr", vnet_key = "app1_dr", address_prefixes = ["10.101.3.0/24"] }
  app1_dr_db    = { name = "snet-db", rg_key = "rg_app1_dr", vnet_key = "app1_dr", address_prefixes = ["10.101.4.0/24"] }

  # Spoke: App2-Prod (10.102.0.0/16)
  app2_prod_appgw = { name = "snet-appgw", rg_key = "rg_app2_prod", vnet_key = "app2_prod", address_prefixes = ["10.102.1.0/24"] }
  app2_prod_web   = { name = "snet-web", rg_key = "rg_app2_prod", vnet_key = "app2_prod", address_prefixes = ["10.102.2.0/24"] }
  app2_prod_app   = { name = "snet-app", rg_key = "rg_app2_prod", vnet_key = "app2_prod", address_prefixes = ["10.102.3.0/24"] }
  app2_prod_db    = { name = "snet-db", rg_key = "rg_app2_prod", vnet_key = "app2_prod", address_prefixes = ["10.102.4.0/24"] }
}

# ==============================================================================
# 5. Public IPs
# ==============================================================================
pip = {
  # Hub 1 PIPs
  pip_fw_hub1      = { name = "pip-fw-hub1-ci", rg_key = "rg_hub1" }
  pip_bastion_hub1 = { name = "pip-bastion-hub1-ci", rg_key = "rg_hub1" }
  pip_vpngw_hub1   = { name = "pip-vpngw-hub1-ci", rg_key = "rg_hub1" }

  # Hub 2 PIPs
  pip_fw_hub2      = { name = "pip-fw-hub2-si", rg_key = "rg_hub2" }
  pip_bastion_hub2 = { name = "pip-bastion-hub2-si", rg_key = "rg_hub2" }
  pip_vpngw_hub2   = { name = "pip-vpngw-hub2-si", rg_key = "rg_hub2" }

  # Spoke Application Gateway PIPs
  pip_appgw_app1_prod = { name = "pip-appgw-app1-prod-ci", rg_key = "rg_app1_prod" }
  pip_appgw_app1_dev  = { name = "pip-appgw-app1-dev-ci", rg_key = "rg_app1_dev" }
  pip_appgw_app1_dr   = { name = "pip-appgw-app1-dr-si", rg_key = "rg_app1_dr" }
  pip_appgw_app2_prod = { name = "pip-appgw-app2-prod-si", rg_key = "rg_app2_prod" }
}

# ==============================================================================
# 6. VNet Peerings (Spoke <-> Hub + Global Hub1 <-> Hub2)
# ==============================================================================
peering = {
  # Hub 1 <-> Hub 2 (Global Peering)
  hub1_to_hub2 = { name = "peer-hub1-to-hub2", rg_key = "rg_hub1", local_vnet_key = "hub1", remote_vnet_key = "hub2", allow_forwarded_traffic = true }
  hub2_to_hub1 = { name = "peer-hub2-to-hub1", rg_key = "rg_hub2", local_vnet_key = "hub2", remote_vnet_key = "hub1", allow_forwarded_traffic = true }

  # App1-Prod <-> Hub 1
  app1_prod_to_hub1 = { name = "peer-app1-prod-to-hub1", rg_key = "rg_app1_prod", local_vnet_key = "app1_prod", remote_vnet_key = "hub1", allow_forwarded_traffic = true }
  hub1_to_app1_prod = { name = "peer-hub1-to-app1-prod", rg_key = "rg_hub1", local_vnet_key = "hub1", remote_vnet_key = "app1_prod", allow_forwarded_traffic = true, allow_gateway_transit = true }

  # App1-Dev <-> Hub 1
  app1_dev_to_hub1 = { name = "peer-app1-dev-to-hub1", rg_key = "rg_app1_dev", local_vnet_key = "app1_dev", remote_vnet_key = "hub1", allow_forwarded_traffic = true }
  hub1_to_app1_dev = { name = "peer-hub1-to-app1-dev", rg_key = "rg_hub1", local_vnet_key = "hub1", remote_vnet_key = "app1_dev", allow_forwarded_traffic = true, allow_gateway_transit = true }

  # App1-DR <-> Hub 2
  app1_dr_to_hub2 = { name = "peer-app1-dr-to-hub2", rg_key = "rg_app1_dr", local_vnet_key = "app1_dr", remote_vnet_key = "hub2", allow_forwarded_traffic = true }
  hub2_to_app1_dr = { name = "peer-hub2-to-app1-dr", rg_key = "rg_hub2", local_vnet_key = "hub2", remote_vnet_key = "app1_dr", allow_forwarded_traffic = true, allow_gateway_transit = true }

  # App2-Prod <-> Hub 2
  app2_prod_to_hub2 = { name = "peer-app2-prod-to-hub2", rg_key = "rg_app2_prod", local_vnet_key = "app2_prod", remote_vnet_key = "hub2", allow_forwarded_traffic = true }
  hub2_to_app2_prod = { name = "peer-hub2-to-app2-prod", rg_key = "rg_hub2", local_vnet_key = "hub2", remote_vnet_key = "app2_prod", allow_forwarded_traffic = true, allow_gateway_transit = true }
}

# ==============================================================================
# 7. Network Security Groups & Associations (3-Tier Segmentation)
# ==============================================================================
nsg = {
  nsg_app1_prod_appgw = {
    name   = "nsg-app1-prod-appgw"
    rg_key = "rg_app1_prod"
    rules = [
      { name = "AllowGatewayManager", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "GatewayManager", destination_address_prefix = "*", destination_port_range = "65200-65535" },
      { name = "AllowHttpHttps", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "Internet", destination_address_prefix = "*", destination_port_ranges = ["80", "443"] }
    ]
  }
  nsg_app1_prod_web = {
    name   = "nsg-app1-prod-web"
    rg_key = "rg_app1_prod"
    rules = [
      { name = "AllowFromAppGW", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.1.1.0/24", destination_address_prefix = "10.1.2.0/24", destination_port_ranges = ["80", "443"] },
      { name = "AllowBastionSSH", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.0.2.0/26", destination_address_prefix = "10.1.2.0/24", destination_port_range = "22" }
    ]
  }
  nsg_app1_prod_app = {
    name   = "nsg-app1-prod-app"
    rg_key = "rg_app1_prod"
    rules = [
      { name = "AllowFromWeb", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.1.2.0/24", destination_address_prefix = "10.1.3.0/24", destination_port_range = "8080" },
      { name = "AllowBastionSSH", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.0.2.0/26", destination_address_prefix = "10.1.3.0/24", destination_port_range = "22" }
    ]
  }
  nsg_app1_prod_db = {
    name   = "nsg-app1-prod-db"
    rg_key = "rg_app1_prod"
    rules = [
      { name = "AllowFromApp", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.1.3.0/24", destination_address_prefix = "10.1.4.0/24", destination_port_ranges = ["1433", "3306", "5432"] },
      { name = "AllowBastionSSH", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.0.2.0/26", destination_address_prefix = "10.1.4.0/24", destination_port_range = "22" }
    ]
  }

  # App1-Dev NSGs
  nsg_app1_dev_appgw = {
    name   = "nsg-app1-dev-appgw"
    rg_key = "rg_app1_dev"
    rules = [
      { name = "AllowGatewayManager", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "GatewayManager", destination_address_prefix = "*", destination_port_range = "65200-65535" },
      { name = "AllowHttpHttps", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "Internet", destination_address_prefix = "*", destination_port_ranges = ["80", "443"] }
    ]
  }
  nsg_app1_dev_web = {
    name   = "nsg-app1-dev-web"
    rg_key = "rg_app1_dev"
    rules = [
      { name = "AllowFromAppGW", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.2.1.0/24", destination_address_prefix = "10.2.2.0/24", destination_port_ranges = ["80", "443"] },
      { name = "AllowBastionSSH", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.0.2.0/26", destination_address_prefix = "10.2.2.0/24", destination_port_range = "22" }
    ]
  }
  nsg_app1_dev_app = {
    name   = "nsg-app1-dev-app"
    rg_key = "rg_app1_dev"
    rules = [
      { name = "AllowFromWeb", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.2.2.0/24", destination_address_prefix = "10.2.3.0/24", destination_port_range = "8080" },
      { name = "AllowBastionSSH", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.0.2.0/26", destination_address_prefix = "10.2.3.0/24", destination_port_range = "22" }
    ]
  }
  nsg_app1_dev_db = {
    name   = "nsg-app1-dev-db"
    rg_key = "rg_app1_dev"
    rules = [
      { name = "AllowFromApp", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.2.3.0/24", destination_address_prefix = "10.2.4.0/24", destination_port_ranges = ["1433", "3306", "5432"] },
      { name = "AllowBastionSSH", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.0.2.0/26", destination_address_prefix = "10.2.4.0/24", destination_port_range = "22" }
    ]
  }

  # App1-DR NSGs
  nsg_app1_dr_appgw = {
    name   = "nsg-app1-dr-appgw"
    rg_key = "rg_app1_dr"
    rules = [
      { name = "AllowGatewayManager", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "GatewayManager", destination_address_prefix = "*", destination_port_range = "65200-65535" },
      { name = "AllowHttpHttps", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "Internet", destination_address_prefix = "*", destination_port_ranges = ["80", "443"] }
    ]
  }
  nsg_app1_dr_web = {
    name   = "nsg-app1-dr-web"
    rg_key = "rg_app1_dr"
    rules = [
      { name = "AllowFromAppGW", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.101.1.0/24", destination_address_prefix = "10.101.2.0/24", destination_port_ranges = ["80", "443"] },
      { name = "AllowBastionSSH", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.100.2.0/26", destination_address_prefix = "10.101.2.0/24", destination_port_range = "22" }
    ]
  }
  nsg_app1_dr_app = {
    name   = "nsg-app1-dr-app"
    rg_key = "rg_app1_dr"
    rules = [
      { name = "AllowFromWeb", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.101.2.0/24", destination_address_prefix = "10.101.3.0/24", destination_port_range = "8080" },
      { name = "AllowBastionSSH", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.100.2.0/26", destination_address_prefix = "10.101.3.0/24", destination_port_range = "22" }
    ]
  }
  nsg_app1_dr_db = {
    name   = "nsg-app1-dr-db"
    rg_key = "rg_app1_dr"
    rules = [
      { name = "AllowFromApp", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.101.3.0/24", destination_address_prefix = "10.101.4.0/24", destination_port_ranges = ["1433", "3306", "5432"] },
      { name = "AllowBastionSSH", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.100.2.0/26", destination_address_prefix = "10.101.4.0/24", destination_port_range = "22" }
    ]
  }

  # App2-Prod NSGs
  nsg_app2_prod_appgw = {
    name   = "nsg-app2-prod-appgw"
    rg_key = "rg_app2_prod"
    rules = [
      { name = "AllowGatewayManager", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "GatewayManager", destination_address_prefix = "*", destination_port_range = "65200-65535" },
      { name = "AllowHttpHttps", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "Internet", destination_address_prefix = "*", destination_port_ranges = ["80", "443"] }
    ]
  }
  nsg_app2_prod_web = {
    name   = "nsg-app2-prod-web"
    rg_key = "rg_app2_prod"
    rules = [
      { name = "AllowFromAppGW", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.102.1.0/24", destination_address_prefix = "10.102.2.0/24", destination_port_ranges = ["80", "443"] },
      { name = "AllowBastionSSH", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.100.2.0/26", destination_address_prefix = "10.102.2.0/24", destination_port_range = "22" }
    ]
  }
  nsg_app2_prod_app = {
    name   = "nsg-app2-prod-app"
    rg_key = "rg_app2_prod"
    rules = [
      { name = "AllowFromWeb", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.102.2.0/24", destination_address_prefix = "10.102.3.0/24", destination_port_range = "8080" },
      { name = "AllowBastionSSH", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.100.2.0/26", destination_address_prefix = "10.102.3.0/24", destination_port_range = "22" }
    ]
  }
  nsg_app2_prod_db = {
    name   = "nsg-app2-prod-db"
    rg_key = "rg_app2_prod"
    rules = [
      { name = "AllowFromApp", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.102.3.0/24", destination_address_prefix = "10.102.4.0/24", destination_port_ranges = ["1433", "3306", "5432"] },
      { name = "AllowBastionSSH", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_address_prefix = "10.100.2.0/26", destination_address_prefix = "10.102.4.0/24", destination_port_range = "22" }
    ]
  }
}

nsg_assoc = {
  app1_prod_appgw = { subnet_key = "app1_prod_appgw", nsg_key = "nsg_app1_prod_appgw" }
  app1_prod_web   = { subnet_key = "app1_prod_web", nsg_key = "nsg_app1_prod_web" }
  app1_prod_app   = { subnet_key = "app1_prod_app", nsg_key = "nsg_app1_prod_app" }
  app1_prod_db    = { subnet_key = "app1_prod_db", nsg_key = "nsg_app1_prod_db" }

  app1_dev_appgw = { subnet_key = "app1_dev_appgw", nsg_key = "nsg_app1_dev_appgw" }
  app1_dev_web   = { subnet_key = "app1_dev_web", nsg_key = "nsg_app1_dev_web" }
  app1_dev_app   = { subnet_key = "app1_dev_app", nsg_key = "nsg_app1_dev_app" }
  app1_dev_db    = { subnet_key = "app1_dev_db", nsg_key = "nsg_app1_dev_db" }

  app1_dr_appgw = { subnet_key = "app1_dr_appgw", nsg_key = "nsg_app1_dr_appgw" }
  app1_dr_web   = { subnet_key = "app1_dr_web", nsg_key = "nsg_app1_dr_web" }
  app1_dr_app   = { subnet_key = "app1_dr_app", nsg_key = "nsg_app1_dr_app" }
  app1_dr_db    = { subnet_key = "app1_dr_db", nsg_key = "nsg_app1_dr_db" }

  app2_prod_appgw = { subnet_key = "app2_prod_appgw", nsg_key = "nsg_app2_prod_appgw" }
  app2_prod_web   = { subnet_key = "app2_prod_web", nsg_key = "nsg_app2_prod_web" }
  app2_prod_app   = { subnet_key = "app2_prod_app", nsg_key = "nsg_app2_prod_app" }
  app2_prod_db    = { subnet_key = "app2_prod_db", nsg_key = "nsg_app2_prod_db" }
}

# ==============================================================================
# 8. Firewall Manager Common Policy & Hub Firewalls
# ==============================================================================
fw_policy = {
  common = {
    name                     = "fwpol-multihub-common"
    rg_key                   = "rg_fw_manager"
    sku                      = "Standard"
    threat_intelligence_mode = "Alert"
    dns_proxy_enabled        = true
  }
}

fw_rcg = {
  common_rcg = {
    name       = "rcg-multihub-common"
    policy_key = "common"
    priority   = 100
    network_rule_collections = [
      {
        name     = "nrc-cross-region-spokes"
        priority = 100
        action   = "Allow"
        rules = [
          {
            name                  = "Allow-CI-to-SI-Spokes"
            protocols             = ["TCP", "UDP"]
            source_addresses      = ["10.1.0.0/16", "10.2.0.0/16"]
            destination_addresses = ["10.101.0.0/16", "10.102.0.0/16"]
            destination_ports     = ["80", "443", "1433", "3306", "5432", "8080"]
          },
          {
            name                  = "Allow-SI-to-CI-Spokes"
            protocols             = ["TCP", "UDP"]
            source_addresses      = ["10.101.0.0/16", "10.102.0.0/16"]
            destination_addresses = ["10.1.0.0/16", "10.2.0.0/16"]
            destination_ports     = ["80", "443", "1433", "3306", "5432", "8080"]
          },
          {
            name                  = "Allow-DNS-NTP-Outbound"
            protocols             = ["UDP", "TCP"]
            source_addresses      = ["10.1.0.0/16", "10.2.0.0/16", "10.101.0.0/16", "10.102.0.0/16"]
            destination_addresses = ["*"]
            destination_ports     = ["53", "123"]
          }
        ]
      }
    ]
    application_rule_collections = [
      {
        name     = "arc-azure-updates-monitoring"
        priority = 200
        action   = "Allow"
        rules = [
          {
            name              = "Allow-Ubuntu-And-AzureMonitor"
            source_addresses  = ["10.1.0.0/16", "10.2.0.0/16", "10.101.0.0/16", "10.102.0.0/16"]
            destination_fqdns = ["*.ubuntu.com", "*.microsoft.com", "*.azure.com", "*.windows.net", "*.ods.opinsights.azure.com", "*.oms.opinsights.azure.com"]
            protocol_type     = "Https"
            protocol_port     = 443
          }
        ]
      }
    ]
  }
}

fw = {
  fw_hub1 = {
    name       = "afw-hub1-ci"
    rg_key     = "rg_hub1"
    subnet_key = "hub1_fw"
    pip_key    = "pip_fw_hub1"
    policy_key = "common"
  }
  fw_hub2 = {
    name       = "afw-hub2-si"
    rg_key     = "rg_hub2"
    subnet_key = "hub2_fw"
    pip_key    = "pip_fw_hub2"
    policy_key = "common"
  }
}

# ==============================================================================
# 9. Cross-Region UDRs (Spoke -> FW1 -> FW2 -> Spoke)
# ==============================================================================
udr = {
  # Hub 1 AzureFirewallSubnet UDR (traffic to South India spokes -> FW2)
  udr_fw_hub1 = {
    name                          = "udr-fw-hub1-ci"
    rg_key                        = "rg_hub1"
    bgp_route_propagation_enabled = false
    routes = [
      { name = "to-app1-dr", address_prefix = "10.101.0.0/16", next_hop_type = "VirtualAppliance", next_hop_fw_key = "fw_hub2" },
      { name = "to-app2-prod", address_prefix = "10.102.0.0/16", next_hop_type = "VirtualAppliance", next_hop_fw_key = "fw_hub2" },
      { name = "fw-internet", address_prefix = "0.0.0.0/0", next_hop_type = "Internet" }
    ]
  }
  # Hub 2 AzureFirewallSubnet UDR (traffic to Central India spokes -> FW1)
  udr_fw_hub2 = {
    name                          = "udr-fw-hub2-si"
    rg_key                        = "rg_hub2"
    bgp_route_propagation_enabled = false
    routes = [
      { name = "to-app1-prod", address_prefix = "10.1.0.0/16", next_hop_type = "VirtualAppliance", next_hop_fw_key = "fw_hub1" },
      { name = "to-app1-dev", address_prefix = "10.2.0.0/16", next_hop_type = "VirtualAppliance", next_hop_fw_key = "fw_hub1" },
      { name = "fw-internet", address_prefix = "0.0.0.0/0", next_hop_type = "Internet" }
    ]
  }
  # Central India Spokes (Web/App/DB subnets) -> FW1
  udr_spoke_ci = {
    name                          = "udr-spokes-ci"
    rg_key                        = "rg_app1_prod"
    bgp_route_propagation_enabled = false
    routes = [
      { name = "default-to-fw1", address_prefix = "0.0.0.0/0", next_hop_type = "VirtualAppliance", next_hop_fw_key = "fw_hub1" },
      { name = "to-app1-dr", address_prefix = "10.101.0.0/16", next_hop_type = "VirtualAppliance", next_hop_fw_key = "fw_hub1" },
      { name = "to-app2-prod", address_prefix = "10.102.0.0/16", next_hop_type = "VirtualAppliance", next_hop_fw_key = "fw_hub1" }
    ]
  }
  # Central India AppGW subnets (keep 0.0.0.0/0 -> Internet for AppGW v2 health!)
  udr_appgw_ci = {
    name                          = "udr-appgw-ci"
    rg_key                        = "rg_app1_prod"
    bgp_route_propagation_enabled = false
    routes = [
      { name = "appgw-internet", address_prefix = "0.0.0.0/0", next_hop_type = "Internet" },
      { name = "to-app1-dr", address_prefix = "10.101.0.0/16", next_hop_type = "VirtualAppliance", next_hop_fw_key = "fw_hub1" },
      { name = "to-app2-prod", address_prefix = "10.102.0.0/16", next_hop_type = "VirtualAppliance", next_hop_fw_key = "fw_hub1" }
    ]
  }
  # South India Spokes (Web/App/DB subnets) -> FW2
  udr_spoke_si = {
    name                          = "udr-spokes-si"
    rg_key                        = "rg_app1_dr"
    bgp_route_propagation_enabled = false
    routes = [
      { name = "default-to-fw2", address_prefix = "0.0.0.0/0", next_hop_type = "VirtualAppliance", next_hop_fw_key = "fw_hub2" },
      { name = "to-app1-prod", address_prefix = "10.1.0.0/16", next_hop_type = "VirtualAppliance", next_hop_fw_key = "fw_hub2" },
      { name = "to-app1-dev", address_prefix = "10.2.0.0/16", next_hop_type = "VirtualAppliance", next_hop_fw_key = "fw_hub2" }
    ]
  }
  # South India AppGW subnets
  udr_appgw_si = {
    name                          = "udr-appgw-si"
    rg_key                        = "rg_app1_dr"
    bgp_route_propagation_enabled = false
    routes = [
      { name = "appgw-internet", address_prefix = "0.0.0.0/0", next_hop_type = "Internet" },
      { name = "to-app1-prod", address_prefix = "10.1.0.0/16", next_hop_type = "VirtualAppliance", next_hop_fw_key = "fw_hub2" },
      { name = "to-app1-dev", address_prefix = "10.2.0.0/16", next_hop_type = "VirtualAppliance", next_hop_fw_key = "fw_hub2" }
    ]
  }
}

udr_assoc = {
  # Both AzureFirewallSubnets
  fw_hub1 = { subnet_key = "hub1_fw", udr_key = "udr_fw_hub1" }
  fw_hub2 = { subnet_key = "hub2_fw", udr_key = "udr_fw_hub2" }

  # Central India Spokes
  app1_prod_appgw = { subnet_key = "app1_prod_appgw", udr_key = "udr_appgw_ci" }
  app1_prod_web   = { subnet_key = "app1_prod_web", udr_key = "udr_spoke_ci" }
  app1_prod_app   = { subnet_key = "app1_prod_app", udr_key = "udr_spoke_ci" }
  app1_prod_db    = { subnet_key = "app1_prod_db", udr_key = "udr_spoke_ci" }

  app1_dev_appgw = { subnet_key = "app1_dev_appgw", udr_key = "udr_appgw_ci" }
  app1_dev_web   = { subnet_key = "app1_dev_web", udr_key = "udr_spoke_ci" }
  app1_dev_app   = { subnet_key = "app1_dev_app", udr_key = "udr_spoke_ci" }
  app1_dev_db    = { subnet_key = "app1_dev_db", udr_key = "udr_spoke_ci" }

  # South India Spokes
  app1_dr_appgw = { subnet_key = "app1_dr_appgw", udr_key = "udr_appgw_si" }
  app1_dr_web   = { subnet_key = "app1_dr_web", udr_key = "udr_spoke_si" }
  app1_dr_app   = { subnet_key = "app1_dr_app", udr_key = "udr_spoke_si" }
  app1_dr_db    = { subnet_key = "app1_dr_db", udr_key = "udr_spoke_si" }

  app2_prod_appgw = { subnet_key = "app2_prod_appgw", udr_key = "udr_appgw_si" }
  app2_prod_web   = { subnet_key = "app2_prod_web", udr_key = "udr_spoke_si" }
  app2_prod_app   = { subnet_key = "app2_prod_app", udr_key = "udr_spoke_si" }
  app2_prod_db    = { subnet_key = "app2_prod_db", udr_key = "udr_spoke_si" }
}

# ==============================================================================
# 10. Hub Bastions & VPN Gateways
# ==============================================================================
bastion = {
  bastion_hub1 = { name = "bas-hub1-ci", rg_key = "rg_hub1", subnet_key = "hub1_bastion", pip_key = "pip_bastion_hub1" }
  bastion_hub2 = { name = "bas-hub2-si", rg_key = "rg_hub2", subnet_key = "hub2_bastion", pip_key = "pip_bastion_hub2" }
}

vpn_gw = {
  vpn_hub1 = { name = "vpngw-hub1-ci", rg_key = "rg_hub1", subnet_key = "hub1_gw", pip_key = "pip_vpngw_hub1" }
  vpn_hub2 = { name = "vpngw-hub2-si", rg_key = "rg_hub2", subnet_key = "hub2_gw", pip_key = "pip_vpngw_hub2" }
}

# ==============================================================================
# 11. Private DNS Zones & Links (Linked to ALL 6 VNets)
# ==============================================================================
dns = {
  vault = { name = "privatelink.vaultcore.azure.net", rg_key = "rg_dns" }
  sql   = { name = "privatelink.database.windows.net", rg_key = "rg_dns" }
  blob  = { name = "privatelink.blob.core.windows.net", rg_key = "rg_dns" }
}

dns_link = {
  vault_hub1      = { name = "link-vault-hub1", rg_key = "rg_dns", dns_key = "vault", vnet_key = "hub1" }
  vault_hub2      = { name = "link-vault-hub2", rg_key = "rg_dns", dns_key = "vault", vnet_key = "hub2" }
  vault_app1_prod = { name = "link-vault-app1-prod", rg_key = "rg_dns", dns_key = "vault", vnet_key = "app1_prod" }
  vault_app1_dev  = { name = "link-vault-app1-dev", rg_key = "rg_dns", dns_key = "vault", vnet_key = "app1_dev" }
  vault_app1_dr   = { name = "link-vault-app1-dr", rg_key = "rg_dns", dns_key = "vault", vnet_key = "app1_dr" }
  vault_app2_prod = { name = "link-vault-app2-prod", rg_key = "rg_dns", dns_key = "vault", vnet_key = "app2_prod" }

  sql_hub1      = { name = "link-sql-hub1", rg_key = "rg_dns", dns_key = "sql", vnet_key = "hub1" }
  sql_hub2      = { name = "link-sql-hub2", rg_key = "rg_dns", dns_key = "sql", vnet_key = "hub2" }
  sql_app1_prod = { name = "link-sql-app1-prod", rg_key = "rg_dns", dns_key = "sql", vnet_key = "app1_prod" }
  sql_app1_dev  = { name = "link-sql-app1-dev", rg_key = "rg_dns", dns_key = "sql", vnet_key = "app1_dev" }
  sql_app1_dr   = { name = "link-sql-app1-dr", rg_key = "rg_dns", dns_key = "sql", vnet_key = "app1_dr" }
  sql_app2_prod = { name = "link-sql-app2-prod", rg_key = "rg_dns", dns_key = "sql", vnet_key = "app2_prod" }

  blob_hub1      = { name = "link-blob-hub1", rg_key = "rg_dns", dns_key = "blob", vnet_key = "hub1" }
  blob_hub2      = { name = "link-blob-hub2", rg_key = "rg_dns", dns_key = "blob", vnet_key = "hub2" }
  blob_app1_prod = { name = "link-blob-app1-prod", rg_key = "rg_dns", dns_key = "blob", vnet_key = "app1_prod" }
  blob_app1_dev  = { name = "link-blob-app1-dev", rg_key = "rg_dns", dns_key = "blob", vnet_key = "app1_dev" }
  blob_app1_dr   = { name = "link-blob-app1-dr", rg_key = "rg_dns", dns_key = "blob", vnet_key = "app1_dr" }
  blob_app2_prod = { name = "link-blob-app2-prod", rg_key = "rg_dns", dns_key = "blob", vnet_key = "app2_prod" }
}

# ==============================================================================
# 12. Key Vaults (Replace suffix to ensure globally unique names)
# ==============================================================================
kv = {
  kv_app1_prod = { name = "kv-app1-prod-ci-001", rg_key = "rg_app1_prod" }
  kv_app1_dev  = { name = "kv-app1-dev-ci-001", rg_key = "rg_app1_dev" }
  kv_app1_dr   = { name = "kv-app1-dr-si-001", rg_key = "rg_app1_dr" }
  kv_app2_prod = { name = "kv-app2-prod-si-001", rg_key = "rg_app2_prod" }
}

# ==============================================================================
# 13. 3-Tier Workloads (Web, App, DB VMs across all 4 Spokes)
# ==============================================================================
vm = {
  # App1-Prod (Central India)
  vm_app1_prod_web = { name = "vm-app1-prod-web", rg_key = "rg_app1_prod", subnet_key = "app1_prod_web", admin_username = "azureadmin", private_ip_address = "10.1.2.10" }
  vm_app1_prod_app = { name = "vm-app1-prod-app", rg_key = "rg_app1_prod", subnet_key = "app1_prod_app", admin_username = "azureadmin", private_ip_address = "10.1.3.10" }
  vm_app1_prod_db  = { name = "vm-app1-prod-db", rg_key = "rg_app1_prod", subnet_key = "app1_prod_db", admin_username = "azureadmin", private_ip_address = "10.1.4.10" }

  # App1-Dev (Central India)
  vm_app1_dev_web = { name = "vm-app1-dev-web", rg_key = "rg_app1_dev", subnet_key = "app1_dev_web", admin_username = "azureadmin", private_ip_address = "10.2.2.10" }
  vm_app1_dev_app = { name = "vm-app1-dev-app", rg_key = "rg_app1_dev", subnet_key = "app1_dev_app", admin_username = "azureadmin", private_ip_address = "10.2.3.10" }
  vm_app1_dev_db  = { name = "vm-app1-dev-db", rg_key = "rg_app1_dev", subnet_key = "app1_dev_db", admin_username = "azureadmin", private_ip_address = "10.2.4.10" }

  # App1-DR (South India)
  vm_app1_dr_web = { name = "vm-app1-dr-web", rg_key = "rg_app1_dr", subnet_key = "app1_dr_web", admin_username = "azureadmin", private_ip_address = "10.101.2.10" }
  vm_app1_dr_app = { name = "vm-app1-dr-app", rg_key = "rg_app1_dr", subnet_key = "app1_dr_app", admin_username = "azureadmin", private_ip_address = "10.101.3.10" }
  vm_app1_dr_db  = { name = "vm-app1-dr-db", rg_key = "rg_app1_dr", subnet_key = "app1_dr_db", admin_username = "azureadmin", private_ip_address = "10.101.4.10" }

  # App2-Prod (South India)
  vm_app2_prod_web = { name = "vm-app2-prod-web", rg_key = "rg_app2_prod", subnet_key = "app2_prod_web", admin_username = "azureadmin", private_ip_address = "10.102.2.10" }
  vm_app2_prod_app = { name = "vm-app2-prod-app", rg_key = "rg_app2_prod", subnet_key = "app2_prod_app", admin_username = "azureadmin", private_ip_address = "10.102.3.10" }
  vm_app2_prod_db  = { name = "vm-app2-prod-db", rg_key = "rg_app2_prod", subnet_key = "app2_prod_db", admin_username = "azureadmin", private_ip_address = "10.102.4.10" }
}

# ==============================================================================
# 14. WAF Policies & Application Gateways (WAF_v2)
# ==============================================================================
waf = {
  waf_app1_prod = { name = "waf-app1-prod-ci", rg_key = "rg_app1_prod" }
  waf_app1_dev  = { name = "waf-app1-dev-ci", rg_key = "rg_app1_dev" }
  waf_app1_dr   = { name = "waf-app1-dr-si", rg_key = "rg_app1_dr" }
  waf_app2_prod = { name = "waf-app2-prod-si", rg_key = "rg_app2_prod" }
}

appgw = {
  appgw_app1_prod = {
    name            = "appgw-app1-prod-ci"
    rg_key          = "rg_app1_prod"
    subnet_key      = "app1_prod_appgw"
    pip_key         = "pip_appgw_app1_prod"
    waf_key         = "waf_app1_prod"
    backend_vm_keys = ["vm_app1_prod_web"]
  }
  appgw_app1_dev = {
    name            = "appgw-app1-dev-ci"
    rg_key          = "rg_app1_dev"
    subnet_key      = "app1_dev_appgw"
    pip_key         = "pip_appgw_app1_dev"
    waf_key         = "waf_app1_dev"
    backend_vm_keys = ["vm_app1_dev_web"]
  }
  appgw_app1_dr = {
    name            = "appgw-app1-dr-si"
    rg_key          = "rg_app1_dr"
    subnet_key      = "app1_dr_appgw"
    pip_key         = "pip_appgw_app1_dr"
    waf_key         = "waf_app1_dr"
    backend_vm_keys = ["vm_app1_dr_web"]
  }
  appgw_app2_prod = {
    name            = "appgw-app2-prod-si"
    rg_key          = "rg_app2_prod"
    subnet_key      = "app2_prod_appgw"
    pip_key         = "pip_appgw_app2_prod"
    waf_key         = "waf_app2_prod"
    backend_vm_keys = ["vm_app2_prod_web"]
  }
}

# ==============================================================================
# 15. Azure Front Door (App1 Active-Passive Failover: Prod -> DR)
# ==============================================================================
fd_profile = {
  fd_app1 = {
    name     = "afd-app1-multihub-001"
    rg_key   = "rg_frontdoor"
    sku_name = "Premium_AzureFrontDoor"
  }
}

fd_endpoint = {
  ep_app1 = {
    name        = "ep-app1-global-001"
    profile_key = "fd_app1"
  }
}

fd_origin_group = {
  og_app1 = {
    name        = "og-app1-failover"
    profile_key = "fd_app1"
  }
}

fd_origin = {
  origin_app1_prod = {
    name             = "origin-app1-prod-ci"
    origin_group_key = "og_app1"
    pip_key          = "pip_appgw_app1_prod"
    priority         = 1 # Primary (Central India)
    weight           = 1000
  }
  origin_app1_dr = {
    name             = "origin-app1-dr-si"
    origin_group_key = "og_app1"
    pip_key          = "pip_appgw_app1_dr"
    priority         = 2 # Secondary Failover DR (South India)
    weight           = 1000
  }
}

fd_route = {
  route_app1 = {
    name             = "route-app1-default"
    endpoint_key     = "ep_app1"
    origin_group_key = "og_app1"
    origin_keys      = ["origin_app1_prod", "origin_app1_dr"]
  }
}

fd_waf = {
  waf_fd_app1 = {
    name   = "waffdapp1001"
    rg_key = "rg_frontdoor"
  }
}

fd_sec_policy = {
  sec_app1 = {
    name         = "sec-app1-waf"
    profile_key  = "fd_app1"
    waf_key      = "waf_fd_app1"
    endpoint_key = "ep_app1"
  }
}

# ==============================================================================
# 16. Storage Account (ASR Cache in Primary Region Central India)
# ==============================================================================
sa = {
  sa_asr_cache_ci = {
    name                     = "stmasrcacheci001" # Must be globally unique, lowercase, 3-24 chars
    rg_key                   = "rg_mgmt_ci"
    account_tier             = "Standard"
    account_replication_type = "GRS"
  }
}

# ==============================================================================
# 17. Monitoring: Log Analytics, Action Group, Diagnostics & Alerts
# ==============================================================================
law = {
  law_ci = {
    name              = "law-multihub-ci-001"
    rg_key            = "rg_mgmt_ci"
    retention_in_days = 30
  }
  law_si = {
    name              = "law-multihub-dr-si-001"
    rg_key            = "rg_mgmt_si"
    retention_in_days = 30
  }
}

action_group = {
  ag_ops = {
    name       = "ag-multihub-ops"
    rg_key     = "rg_mgmt_ci"
    short_name = "mhops"
    email_receivers = [
      {
        name          = "platform-ops"
        email_address = "devops-alerts@example.com"
      }
    ]
  }
}

diag_setting = {
  diag_fw_hub1         = { name = "diag-fw-hub1", target_key = "fw_hub1", law_key = "law_ci" }
  diag_fw_hub2         = { name = "diag-fw-hub2", target_key = "fw_hub2", law_key = "law_si" }
  diag_bastion_hub1    = { name = "diag-bastion-hub1", target_key = "bastion_hub1", law_key = "law_ci" }
  diag_bastion_hub2    = { name = "diag-bastion-hub2", target_key = "bastion_hub2", law_key = "law_si" }
  diag_vpn_hub1        = { name = "diag-vpn-hub1", target_key = "vpn_hub1", law_key = "law_ci" }
  diag_vpn_hub2        = { name = "diag-vpn-hub2", target_key = "vpn_hub2", law_key = "law_si" }
  diag_appgw_app1_prod = { name = "diag-appgw-app1-prod", target_key = "appgw_app1_prod", law_key = "law_ci" }
  diag_appgw_app1_dev  = { name = "diag-appgw-app1-dev", target_key = "appgw_app1_dev", law_key = "law_ci" }
  diag_appgw_app1_dr   = { name = "diag-appgw-app1-dr", target_key = "appgw_app1_dr", law_key = "law_si" }
  diag_appgw_app2_prod = { name = "diag-appgw-app2-prod", target_key = "appgw_app2_prod", law_key = "law_si" }
  diag_kv_app1_prod    = { name = "diag-kv-app1-prod", target_key = "kv_app1_prod", law_key = "law_ci", log_category_groups = ["audit"] }
  diag_kv_app1_dr      = { name = "diag-kv-app1-dr", target_key = "kv_app1_dr", law_key = "law_si", log_category_groups = ["audit"] }
  diag_fd_app1         = { name = "diag-fd-app1", target_key = "fd_app1", law_key = "law_ci" }
}

metric_alert = {
  alert_fw_hub1_health = {
    name             = "alert-fw-hub1-health"
    rg_key           = "rg_mgmt_ci"
    target_key       = "fw_hub1"
    description      = "Alert when Hub 1 Firewall health drops below 90%"
    severity         = 1
    metric_namespace = "Microsoft.Network/azureFirewalls"
    metric_name      = "FirewallHealth"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 90
    action_group_key = "ag_ops"
  }
  alert_fw_hub2_health = {
    name             = "alert-fw-hub2-health"
    rg_key           = "rg_mgmt_si"
    target_key       = "fw_hub2"
    description      = "Alert when Hub 2 Firewall health drops below 90%"
    severity         = 1
    metric_namespace = "Microsoft.Network/azureFirewalls"
    metric_name      = "FirewallHealth"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 90
    action_group_key = "ag_ops"
  }
  alert_appgw_app1_prod_unhealthy = {
    name             = "alert-appgw-app1-prod-unhealthy"
    rg_key           = "rg_mgmt_ci"
    target_key       = "appgw_app1_prod"
    description      = "Alert when App1-Prod AppGW has unhealthy backend hosts"
    severity         = 1
    metric_namespace = "Microsoft.Network/applicationGateways"
    metric_name      = "UnhealthyHostCount"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 0
    action_group_key = "ag_ops"
  }
  alert_vm_app1_prod_web_cpu = {
    name             = "alert-vm-app1-prod-web-cpu"
    rg_key           = "rg_mgmt_ci"
    target_key       = "vm_app1_prod_web"
    description      = "Alert when App1-Prod Web VM CPU exceeds 80%"
    severity         = 2
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
    action_group_key = "ag_ops"
  }
}

activity_alert = {
  alert_app1_prod_health = {
    name             = "alert-app1-prod-service-health"
    rg_key           = "rg_mgmt_ci"
    scope_rg_key     = "rg_app1_prod"
    description      = "Service health alert for App1-Prod RG"
    category         = "ServiceHealth"
    action_group_key = "ag_ops"
  }
  alert_app1_dr_delete = {
    name             = "alert-app1-dr-resource-delete"
    rg_key           = "rg_mgmt_si"
    scope_rg_key     = "rg_app1_dr"
    description      = "Alert on deletion activity in App1-DR RG"
    category         = "Administrative"
    operation_name   = "Microsoft.Resources/subscriptions/resourcegroups/delete"
    action_group_key = "ag_ops"
  }
}

# ==============================================================================
# 18. Disaster Recovery: Recovery Services Vault (South India), Backup & ASR
# ==============================================================================
rsv = {
  rsv_ci = {
    name                         = "rsv-multihub-ci-001"
    rg_key                       = "rg_mgmt_ci"
    storage_mode_type            = "GeoRedundant"
    cross_region_restore_enabled = true
    soft_delete_enabled          = true
  }
  rsv_dr_si = {
    name                         = "rsv-multihub-dr-si-001"
    rg_key                       = "rg_mgmt_si"
    storage_mode_type            = "GeoRedundant"
    cross_region_restore_enabled = true
    soft_delete_enabled          = true
  }
}

backup_policy_vm = {
  daily_ci = {
    name                   = "bpol-app1-prod-daily-ci"
    rg_key                 = "rg_mgmt_ci"
    rsv_key                = "rsv_ci"
    timezone               = "India Standard Time"
    frequency              = "Daily"
    time                   = "23:00"
    daily_retention_days   = 30
    weekly_retention_weeks = 12
  }
  daily_si = {
    name                   = "bpol-app1-dr-daily-si"
    rg_key                 = "rg_mgmt_si"
    rsv_key                = "rsv_dr_si"
    timezone               = "India Standard Time"
    frequency              = "Daily"
    time                   = "23:00"
    daily_retention_days   = 30
    weekly_retention_weeks = 12
  }
}

backup_protected_vm = {
  # Central India VMs -> Central India RSV (with GeoRedundant + Cross-Region Restore)
  bkp_app1_prod_web = { rg_key = "rg_mgmt_ci", rsv_key = "rsv_ci", vm_key = "vm_app1_prod_web", policy_key = "daily_ci" }
  bkp_app1_prod_app = { rg_key = "rg_mgmt_ci", rsv_key = "rsv_ci", vm_key = "vm_app1_prod_app", policy_key = "daily_ci" }
  bkp_app1_prod_db  = { rg_key = "rg_mgmt_ci", rsv_key = "rsv_ci", vm_key = "vm_app1_prod_db", policy_key = "daily_ci" }

  # South India VMs -> South India RSV
  bkp_app1_dr_web = { rg_key = "rg_mgmt_si", rsv_key = "rsv_dr_si", vm_key = "vm_app1_dr_web", policy_key = "daily_si" }
  bkp_app1_dr_app = { rg_key = "rg_mgmt_si", rsv_key = "rsv_dr_si", vm_key = "vm_app1_dr_app", policy_key = "daily_si" }
  bkp_app1_dr_db  = { rg_key = "rg_mgmt_si", rsv_key = "rsv_dr_si", vm_key = "vm_app1_dr_db", policy_key = "daily_si" }
}

asr_fabric = {
  fabric_ci = { name = "asr-fabric-centralindia", rg_key = "rg_mgmt_si", rsv_key = "rsv_dr_si", location = "Central India" }
  fabric_si = { name = "asr-fabric-southindia", rg_key = "rg_mgmt_si", rsv_key = "rsv_dr_si", location = "South India" }
}

asr_container = {
  container_ci = { name = "asr-container-ci", rg_key = "rg_mgmt_si", rsv_key = "rsv_dr_si", fabric_key = "fabric_ci" }
  container_si = { name = "asr-container-si", rg_key = "rg_mgmt_si", rsv_key = "rsv_dr_si", fabric_key = "fabric_si" }
}

asr_policy = {
  policy_24h = {
    name                                = "asr-policy-24h-ci-to-si"
    rg_key                              = "rg_mgmt_si"
    rsv_key                             = "rsv_dr_si"
    recovery_point_retention_in_minutes = 1440
    app_consistent_snapshot_minutes     = 240
  }
}

asr_container_mapping = {
  map_ci_to_si = {
    name                 = "asr-map-ci-to-si"
    rg_key               = "rg_mgmt_si"
    rsv_key              = "rsv_dr_si"
    source_fabric_key    = "fabric_ci"
    source_container_key = "container_ci"
    target_container_key = "container_si"
    policy_key           = "policy_24h"
  }
}

asr_network_mapping = {
  netmap_app1_prod_to_dr = {
    name              = "asr-netmap-app1-prod-to-dr"
    rg_key            = "rg_mgmt_si"
    rsv_key           = "rsv_dr_si"
    source_fabric_key = "fabric_ci"
    target_fabric_key = "fabric_si"
    source_vnet_key   = "app1_prod"
    target_vnet_key   = "app1_dr"
  }
}

asr_replicated_vm = {
  rep_app1_prod_web = {
    name                 = "rep-app1-prod-web"
    rg_key               = "rg_mgmt_si"
    rsv_key              = "rsv_dr_si"
    source_fabric_key    = "fabric_ci"
    target_fabric_key    = "fabric_si"
    source_container_key = "container_ci"
    target_container_key = "container_si"
    policy_key           = "policy_24h"
    vm_key               = "vm_app1_prod_web"
    source_rg_key        = "rg_app1_prod"
    os_disk_name         = "vm-app1-prod-web-osdisk"
    staging_sa_key       = "sa_asr_cache_ci"
    target_rg_key        = "rg_app1_dr"
    target_vnet_key      = "app1_dr"
    target_subnet_key    = "app1_dr_web"
  }
  rep_app1_prod_app = {
    name                 = "rep-app1-prod-app"
    rg_key               = "rg_mgmt_si"
    rsv_key              = "rsv_dr_si"
    source_fabric_key    = "fabric_ci"
    target_fabric_key    = "fabric_si"
    source_container_key = "container_ci"
    target_container_key = "container_si"
    policy_key           = "policy_24h"
    vm_key               = "vm_app1_prod_app"
    source_rg_key        = "rg_app1_prod"
    os_disk_name         = "vm-app1-prod-app-osdisk"
    staging_sa_key       = "sa_asr_cache_ci"
    target_rg_key        = "rg_app1_dr"
    target_vnet_key      = "app1_dr"
    target_subnet_key    = "app1_dr_app"
  }
  rep_app1_prod_db = {
    name                 = "rep-app1-prod-db"
    rg_key               = "rg_mgmt_si"
    rsv_key              = "rsv_dr_si"
    source_fabric_key    = "fabric_ci"
    target_fabric_key    = "fabric_si"
    source_container_key = "container_ci"
    target_container_key = "container_si"
    policy_key           = "policy_24h"
    vm_key               = "vm_app1_prod_db"
    source_rg_key        = "rg_app1_prod"
    os_disk_name         = "vm-app1-prod-db-osdisk"
    staging_sa_key       = "sa_asr_cache_ci"
    target_rg_key        = "rg_app1_dr"
    target_vnet_key      = "app1_dr"
    target_subnet_key    = "app1_dr_db"
  }
}
