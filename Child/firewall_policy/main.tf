resource "azurerm_firewall_policy" "fw_policy" {
  for_each                 = var.fw_policy
  name                     = each.value.name
  resource_group_name      = var.rg_names[each.value.rg_key]
  location                 = var.rg_locations[each.value.rg_key]
  sku                      = each.value.sku
  threat_intelligence_mode = each.value.threat_intelligence_mode
  tags                     = each.value.tags

  dns {
    proxy_enabled = each.value.dns_proxy_enabled
  }
}

resource "azurerm_firewall_policy_rule_collection_group" "fw_rcg" {
  for_each           = var.fw_rcg
  name               = each.value.name
  firewall_policy_id = azurerm_firewall_policy.fw_policy[each.value.policy_key].id
  priority           = each.value.priority

  dynamic "network_rule_collection" {
    for_each = each.value.network_rule_collections
    content {
      name     = network_rule_collection.value.name
      priority = network_rule_collection.value.priority
      action   = network_rule_collection.value.action

      dynamic "rule" {
        for_each = network_rule_collection.value.rules
        content {
          name                  = rule.value.name
          protocols             = rule.value.protocols
          source_addresses      = rule.value.source_addresses
          destination_addresses = rule.value.destination_addresses
          destination_ports     = rule.value.destination_ports
        }
      }
    }
  }

  dynamic "application_rule_collection" {
    for_each = each.value.application_rule_collections
    content {
      name     = application_rule_collection.value.name
      priority = application_rule_collection.value.priority
      action   = application_rule_collection.value.action

      dynamic "rule" {
        for_each = application_rule_collection.value.rules
        content {
          name              = rule.value.name
          source_addresses  = rule.value.source_addresses
          destination_fqdns = rule.value.destination_fqdns
          protocols {
            type = rule.value.protocol_type
            port = rule.value.protocol_port
          }
        }
      }
    }
  }
}
