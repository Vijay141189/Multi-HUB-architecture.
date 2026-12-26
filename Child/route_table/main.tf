resource "azurerm_route_table" "udr" {
  for_each                      = var.udr
  name                          = each.value.name
  resource_group_name           = var.rg_names[each.value.rg_key]
  location                      = var.rg_locations[each.value.rg_key]
  bgp_route_propagation_enabled = each.value.bgp_route_propagation_enabled
  tags                          = each.value.tags

  dynamic "route" {
    for_each = each.value.routes
    content {
      name           = route.value.name
      address_prefix = route.value.address_prefix
      next_hop_type  = route.value.next_hop_type
      next_hop_in_ip_address = route.value.next_hop_type == "VirtualAppliance" ? (
        route.value.next_hop_fw_key != null ? var.firewall_private_ips[route.value.next_hop_fw_key] : route.value.next_hop_in_ip_address
      ) : null
    }
  }
}
