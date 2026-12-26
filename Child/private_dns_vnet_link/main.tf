resource "azurerm_private_dns_zone_virtual_network_link" "dns_link" {
  for_each              = var.dns_link
  name                  = each.value.name
  resource_group_name   = var.rg_names[each.value.rg_key]
  private_dns_zone_name = var.dns_zone_names[each.value.dns_key]
  virtual_network_id    = var.vnet_ids[each.value.vnet_key]
  registration_enabled  = each.value.registration_enabled
  tags                  = each.value.tags
}
