output "udr_assoc_ids" {
  value = { for k, v in azurerm_subnet_route_table_association.udr_assoc : k => v.id }
}
