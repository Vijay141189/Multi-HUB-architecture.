resource "azurerm_log_analytics_workspace" "law" {
  for_each            = var.law
  name                = each.value.name
  resource_group_name = var.rg_names[each.value.rg_key]
  location            = var.rg_locations[each.value.rg_key]
  sku                 = each.value.sku
  retention_in_days   = each.value.retention_in_days
  tags                = each.value.tags
}

resource "azurerm_monitor_action_group" "action_group" {
  for_each            = var.action_group
  name                = each.value.name
  resource_group_name = var.rg_names[each.value.rg_key]
  short_name          = each.value.short_name
  tags                = each.value.tags

  dynamic "email_receiver" {
    for_each = each.value.email_receivers
    content {
      name                    = email_receiver.value.name
      email_address           = email_receiver.value.email_address
      use_common_alert_schema = true
    }
  }
}

resource "azurerm_monitor_diagnostic_setting" "diag_setting" {
  for_each                   = var.diag_setting
  name                       = each.value.name
  target_resource_id         = var.target_resource_ids[each.value.target_key]
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law[each.value.law_key].id

  dynamic "enabled_log" {
    for_each = each.value.log_categories
    content {
      category = enabled_log.value
    }
  }

  dynamic "enabled_log" {
    for_each = each.value.log_category_groups
    content {
      category_group = enabled_log.value
    }
  }

  dynamic "enabled_metric" {
    for_each = each.value.metric_categories
    content {
      category = enabled_metric.value
    }
  }
}

resource "azurerm_monitor_metric_alert" "metric_alert" {
  for_each            = var.metric_alert
  name                = each.value.name
  resource_group_name = var.rg_names[each.value.rg_key]
  scopes              = [var.target_resource_ids[each.value.target_key]]
  description         = each.value.description
  severity            = each.value.severity
  frequency           = each.value.frequency
  window_size         = each.value.window_size
  tags                = each.value.tags

  criteria {
    metric_namespace = each.value.metric_namespace
    metric_name      = each.value.metric_name
    aggregation      = each.value.aggregation
    operator         = each.value.operator
    threshold        = each.value.threshold
  }

  action {
    action_group_id = azurerm_monitor_action_group.action_group[each.value.action_group_key].id
  }
}

resource "azurerm_monitor_activity_log_alert" "activity_alert" {
  for_each            = var.activity_alert
  name                = each.value.name
  resource_group_name = var.rg_names[each.value.rg_key]
  location            = each.value.location
  scopes              = [var.rg_ids[each.value.scope_rg_key]]
  description         = each.value.description
  tags                = each.value.tags

  criteria {
    category       = each.value.category
    operation_name = each.value.operation_name
  }

  action {
    action_group_id = azurerm_monitor_action_group.action_group[each.value.action_group_key].id
  }
}
