data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "kv" {
  for_each                      = var.kv
  name                          = each.value.name
  resource_group_name           = var.rg_names[each.value.rg_key]
  location                      = var.rg_locations[each.value.rg_key]
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = each.value.sku_name
  soft_delete_retention_days    = each.value.soft_delete_retention_days
  purge_protection_enabled      = each.value.purge_protection_enabled
  enable_rbac_authorization     = each.value.enable_rbac_authorization
  public_network_access_enabled = each.value.public_network_access_enabled
  tags                          = each.value.tags
}
