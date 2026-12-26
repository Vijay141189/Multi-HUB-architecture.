resource "azurerm_bastion_host" "bastion" {
  for_each            = var.bastion
  name                = each.value.name
  resource_group_name = var.rg_names[each.value.rg_key]
  location            = var.rg_locations[each.value.rg_key]
  sku                 = each.value.sku
  tags                = each.value.tags

  ip_configuration {
    name                 = "${each.value.name}-ipconfig"
    subnet_id            = var.subnet_ids[each.value.subnet_key]
    public_ip_address_id = var.pip_ids[each.value.pip_key]
  }
}
