output "sa_ids" {
  value = { for k, v in azurerm_storage_account.sa : k => v.id }
}

output "sa_names" {
  value = { for k, v in azurerm_storage_account.sa : k => v.name }
}
