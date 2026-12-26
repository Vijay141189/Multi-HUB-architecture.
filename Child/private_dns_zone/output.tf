output "dns_zone_ids" {
  value = { for k, v in azurerm_private_dns_zone.dns : k => v.id }
}

output "dns_zone_names" {
  value = { for k, v in azurerm_private_dns_zone.dns : k => v.name }
}
