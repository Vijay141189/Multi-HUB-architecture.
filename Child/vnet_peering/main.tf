resource "azurerm_virtual_network_peering" "peering" {
  for_each                     = var.peering
  name                         = each.value.name
  resource_group_name          = var.rg_names[each.value.rg_key]
  virtual_network_name         = var.vnet_names[each.value.local_vnet_key]
  remote_virtual_network_id    = var.vnet_ids[each.value.remote_vnet_key]
  allow_virtual_network_access = each.value.allow_virtual_network_access
  allow_forwarded_traffic      = each.value.allow_forwarded_traffic
  allow_gateway_transit        = each.value.allow_gateway_transit
  use_remote_gateways          = each.value.use_remote_gateways
}
