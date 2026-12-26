resource "azurerm_management_group" "mg_level1" {
  for_each     = var.mg_level1
  name         = each.value.name
  display_name = each.value.display_name
}

resource "azurerm_management_group" "mg_level2" {
  for_each                   = var.mg_level2
  name                       = each.value.name
  display_name               = each.value.display_name
  parent_management_group_id = azurerm_management_group.mg_level1[each.value.parent_mg_key].id
}

resource "azurerm_management_group_subscription_association" "mg_sub" {
  for_each = var.mg_subscription_association
  management_group_id = contains(keys(azurerm_management_group.mg_level2), each.value.mg_key) ? (
    azurerm_management_group.mg_level2[each.value.mg_key].id
  ) : azurerm_management_group.mg_level1[each.value.mg_key].id
  subscription_id = "/subscriptions/${each.value.subscription_id}"
}
