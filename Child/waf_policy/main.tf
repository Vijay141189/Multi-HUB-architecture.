resource "azurerm_web_application_firewall_policy" "waf" {
  for_each            = var.waf
  name                = each.value.name
  resource_group_name = var.rg_names[each.value.rg_key]
  location            = var.rg_locations[each.value.rg_key]
  tags                = each.value.tags

  policy_settings {
    enabled                     = true
    mode                        = each.value.mode
    request_body_check          = true
    file_upload_limit_in_mb     = 100
    max_request_body_size_in_kb = 128
  }

  managed_rules {
    managed_rule_set {
      type    = "OWASP"
      version = each.value.owasp_version
    }
  }
}
