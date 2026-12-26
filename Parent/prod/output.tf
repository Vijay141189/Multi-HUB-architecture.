output "rg_names" {
  value = module.rg.rg_names
}

output "vnet_ids" {
  value = module.vnet.vnet_ids
}

output "firewall_private_ips" {
  value = module.firewall.fw_private_ips
}

output "front_door_endpoint_hostnames" {
  value = module.front_door.fd_endpoint_hostnames
}

output "appgw_public_ips" {
  value = {
    for k, v in module.pip.pip_ip_addresses : k => v
    if startswith(k, "pip_appgw_")
  }
}

output "key_vault_uris" {
  value = module.key_vault.kv_uris
}

output "log_analytics_workspace_ids" {
  value = module.monitoring.law_ids
}

output "recovery_services_vault_ids" {
  value = module.dr.rsv_ids
}
