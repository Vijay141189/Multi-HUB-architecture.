resource "azurerm_virtual_network_gateway" "vpn_gw" {
  for_each            = var.vpn_gw
  name                = each.value.name
  resource_group_name = var.rg_names[each.value.rg_key]
  location            = var.rg_locations[each.value.rg_key]

  type     = each.value.type
  vpn_type = each.value.vpn_type

  active_active = each.value.active_active
  bgp_enabled   = each.value.bgp_enabled
  sku           = each.value.sku
  generation    = each.value.generation
  tags          = each.value.tags

  ip_configuration {
    name                          = "${each.value.name}-ipconfig"
    public_ip_address_id          = var.pip_ids[each.value.pip_key]
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = var.subnet_ids[each.value.subnet_key]
  }
}
