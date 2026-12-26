resource "azurerm_subnet_network_security_group_association" "nsg_assoc" {
  for_each                  = var.nsg_assoc
  subnet_id                 = var.subnet_ids[each.value.subnet_key]
  network_security_group_id = var.nsg_ids[each.value.nsg_key]
}
