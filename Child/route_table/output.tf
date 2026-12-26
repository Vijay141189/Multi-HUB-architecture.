output "udr_ids" {
  value = { for k, v in azurerm_route_table.udr : k => v.id }
}
