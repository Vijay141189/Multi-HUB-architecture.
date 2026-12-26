resource "azurerm_firewall" "fw" {
  for_each            = var.fw
  name                = each.value.name
  resource_group_name = var.rg_names[each.value.rg_key]
  location            = var.rg_locations[each.value.rg_key]
  sku_name            = each.value.sku_name
  sku_tier            = each.value.sku_tier
  firewall_policy_id  = var.fw_policy_ids[each.value.policy_key]
  zones               = each.value.zones
  tags                = each.value.tags

  ip_configuration {
    name                 = "${each.value.name}-ipconfig"
    subnet_id            = var.subnet_ids[each.value.subnet_key]
    public_ip_address_id = var.pip_ids[each.value.pip_key]
  }
}
