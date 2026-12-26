output "rsv_ids" {
  value = { for k, v in azurerm_recovery_services_vault.rsv : k => v.id }
}

output "rsv_names" {
  value = { for k, v in azurerm_recovery_services_vault.rsv : k => v.name }
}
