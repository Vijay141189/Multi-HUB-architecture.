output "law_ids" {
  value = { for k, v in azurerm_log_analytics_workspace.law : k => v.id }
}

output "action_group_ids" {
  value = { for k, v in azurerm_monitor_action_group.action_group : k => v.id }
}
