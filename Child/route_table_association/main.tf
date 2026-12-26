resource "azurerm_subnet_route_table_association" "udr_assoc" {
  for_each       = var.udr_assoc
  subnet_id      = var.subnet_ids[each.value.subnet_key]
  route_table_id = var.udr_ids[each.value.udr_key]
}
