output "mg_level1_ids" {
  value = { for k, v in azurerm_management_group.mg_level1 : k => v.id }
}

output "mg_level2_ids" {
  value = { for k, v in azurerm_management_group.mg_level2 : k => v.id }
}
