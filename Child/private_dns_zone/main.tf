resource "azurerm_private_dns_zone" "dns" {
  for_each            = var.dns
  name                = each.value.name
  resource_group_name = var.rg_names[each.value.rg_key]
  tags                = each.value.tags
}
