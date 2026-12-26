# ==============================================================================
# 1. Governance: Management Groups (Tenant Root -> Platform / Landing Zones / Sandbox)
# ==============================================================================
module "management_group" {
  source                      = "../../Child/management_group"
  mg_level1                   = var.mg_level1
  mg_level2                   = var.mg_level2
  mg_subscription_association = var.mg_subscription_association
}

# ==============================================================================
# 2. Resource Groups
# ==============================================================================
module "rg" {
  source = "../../Child/rg"
  rg     = var.rg
}

# ==============================================================================
# 3. Core Networking: VNets, Subnets, Public IPs
# ==============================================================================
module "vnet" {
  source       = "../../Child/vnet"
  vnet         = var.vnet
  rg_names     = module.rg.rg_names
  rg_locations = module.rg.rg_locations
}

module "subnet" {
  source     = "../../Child/subnet"
  subnet     = var.subnet
  rg_names   = module.rg.rg_names
  vnet_names = module.vnet.vnet_names
}

module "pip" {
  source       = "../../Child/public_ip"
  pip          = var.pip
  rg_names     = module.rg.rg_names
  rg_locations = module.rg.rg_locations
}

# ==============================================================================
# 4. VNet Peerings (Spoke <-> Hub + Global Hub1 <-> Hub2)
# ==============================================================================
module "vnet_peering" {
  source     = "../../Child/vnet_peering"
  peering    = var.peering
  rg_names   = module.rg.rg_names
  vnet_names = module.vnet.vnet_names
  vnet_ids   = module.vnet.vnet_ids
}

# ==============================================================================
# 5. Network Security Groups & Associations
# ==============================================================================
module "nsg" {
  source       = "../../Child/nsg"
  nsg          = var.nsg
  rg_names     = module.rg.rg_names
  rg_locations = module.rg.rg_locations
}

module "nsg_association" {
  source     = "../../Child/nsg_association"
  nsg_assoc  = var.nsg_assoc
  subnet_ids = module.subnet.subnet_ids
  nsg_ids    = module.nsg.nsg_ids
}

# ==============================================================================
# 6. Firewall Manager Common Policy & Hub Firewalls (Central India & South India)
# ==============================================================================
module "firewall_policy" {
  source       = "../../Child/firewall_policy"
  fw_policy    = var.fw_policy
  fw_rcg       = var.fw_rcg
  rg_names     = module.rg.rg_names
  rg_locations = module.rg.rg_locations
}

module "firewall" {
  source        = "../../Child/firewall"
  fw            = var.fw
  rg_names      = module.rg.rg_names
  rg_locations  = module.rg.rg_locations
  subnet_ids    = module.subnet.subnet_ids
  pip_ids       = module.pip.pip_ids
  fw_policy_ids = module.firewall_policy.fw_policy_ids
}

# ==============================================================================
# 7. Cross-Region Routing: UDRs (Spoke -> FW1 -> FW2 -> Spoke) & Associations
# ==============================================================================
module "route_table" {
  source               = "../../Child/route_table"
  udr                  = var.udr
  rg_names             = module.rg.rg_names
  rg_locations         = module.rg.rg_locations
  firewall_private_ips = module.firewall.fw_private_ips
}

module "route_table_association" {
  source     = "../../Child/route_table_association"
  udr_assoc  = var.udr_assoc
  subnet_ids = module.subnet.subnet_ids
  udr_ids    = module.route_table.udr_ids
}

# ==============================================================================
# 8. Hub Shared Services: Bastion Hosts & VPN Gateways
# ==============================================================================
module "bastion" {
  source       = "../../Child/bastion"
  bastion      = var.bastion
  rg_names     = module.rg.rg_names
  rg_locations = module.rg.rg_locations
  subnet_ids   = module.subnet.subnet_ids
  pip_ids      = module.pip.pip_ids
}

module "vpn_gateway" {
  source       = "../../Child/vpn_gateway"
  vpn_gw       = var.vpn_gw
  rg_names     = module.rg.rg_names
  rg_locations = module.rg.rg_locations
  subnet_ids   = module.subnet.subnet_ids
  pip_ids      = module.pip.pip_ids
}

# ==============================================================================
# 9. Private DNS Zones & Links (linked to all Hub & Spoke VNets)
# ==============================================================================
module "private_dns_zone" {
  source   = "../../Child/private_dns_zone"
  dns      = var.dns
  rg_names = module.rg.rg_names
}

module "private_dns_vnet_link" {
  source         = "../../Child/private_dns_vnet_link"
  dns_link       = var.dns_link
  rg_names       = module.rg.rg_names
  dns_zone_names = module.private_dns_zone.dns_zone_names
  vnet_ids       = module.vnet.vnet_ids
}

# ==============================================================================
# 10. Security: Key Vaults (1 per Spoke)
# ==============================================================================
module "key_vault" {
  source       = "../../Child/key_vault"
  kv           = var.kv
  rg_names     = module.rg.rg_names
  rg_locations = module.rg.rg_locations
}

# ==============================================================================
# 11. Compute: 3-Tier Workloads (Web, App, DB VMs across all 4 Spokes)
# ==============================================================================
module "vm" {
  source            = "../../Child/vm"
  vm                = var.vm
  vm_admin_password = var.vm_admin_password
  rg_names          = module.rg.rg_names
  rg_locations      = module.rg.rg_locations
  subnet_ids        = module.subnet.subnet_ids
}

# ==============================================================================
# 12. Ingress: WAF Policies, Application Gateways & Azure Front Door (App1 Failover)
# ==============================================================================
module "waf_policy" {
  source       = "../../Child/waf_policy"
  waf          = var.waf
  rg_names     = module.rg.rg_names
  rg_locations = module.rg.rg_locations
}

module "app_gateway" {
  source         = "../../Child/app_gateway"
  appgw          = var.appgw
  rg_names       = module.rg.rg_names
  rg_locations   = module.rg.rg_locations
  subnet_ids     = module.subnet.subnet_ids
  pip_ids        = module.pip.pip_ids
  waf_ids        = module.waf_policy.waf_ids
  vm_private_ips = module.vm.vm_private_ips
}

module "front_door" {
  source           = "../../Child/front_door"
  fd_profile       = var.fd_profile
  fd_endpoint      = var.fd_endpoint
  fd_origin_group  = var.fd_origin_group
  fd_origin        = var.fd_origin
  fd_route         = var.fd_route
  fd_waf           = var.fd_waf
  fd_sec_policy    = var.fd_sec_policy
  rg_names         = module.rg.rg_names
  pip_ip_addresses = module.pip.pip_ip_addresses
}

# ==============================================================================
# 13. Storage Accounts (ASR Staging Cache)
# ==============================================================================
module "storage_account" {
  source       = "../../Child/storage_account"
  sa           = var.sa
  rg_names     = module.rg.rg_names
  rg_locations = module.rg.rg_locations
}

# ==============================================================================
# 14. Monitoring: Log Analytics, Action Groups, Diagnostic Settings & Alerts
# ==============================================================================
module "monitoring" {
  source         = "../../Child/monitoring"
  law            = var.law
  action_group   = var.action_group
  diag_setting   = var.diag_setting
  metric_alert   = var.metric_alert
  activity_alert = var.activity_alert
  rg_names       = module.rg.rg_names
  rg_locations   = module.rg.rg_locations
  rg_ids         = module.rg.rg_ids
  target_resource_ids = merge(
    module.firewall.fw_ids,
    module.app_gateway.appgw_ids,
    module.key_vault.kv_ids,
    module.vm.vm_ids,
    module.vpn_gateway.vpn_gw_ids,
    module.bastion.bastion_ids,
    module.front_door.fd_profile_ids
  )
}

# ==============================================================================
# 15. Disaster Recovery: Recovery Services Vault, VM Backup & Azure Site Recovery
# ==============================================================================
module "dr" {
  source                = "../../Child/dr"
  rsv                   = var.rsv
  backup_policy_vm      = var.backup_policy_vm
  backup_protected_vm   = var.backup_protected_vm
  asr_fabric            = var.asr_fabric
  asr_container         = var.asr_container
  asr_policy            = var.asr_policy
  asr_container_mapping = var.asr_container_mapping
  asr_network_mapping   = var.asr_network_mapping
  asr_replicated_vm     = var.asr_replicated_vm
  rg_names              = module.rg.rg_names
  rg_locations          = module.rg.rg_locations
  rg_ids                = module.rg.rg_ids
  vnet_ids              = module.vnet.vnet_ids
  subnet_names          = module.subnet.subnet_names
  vm_ids                = module.vm.vm_ids
  nic_ids               = module.vm.nic_ids
  sa_ids                = module.storage_account.sa_ids
}
