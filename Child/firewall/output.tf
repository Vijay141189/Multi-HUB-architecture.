output "fw_ids" {
  value = { for k, v in azurerm_firewall.fw : k => v.id }
}

output "fw_private_ips" {
  value = { for k, v in azurerm_firewall.fw : k => v.ip_configuration[0].private_ip_address }
}

output "fw_names" {
  value = { for k, v in azurerm_firewall.fw : k => v.name }
}
