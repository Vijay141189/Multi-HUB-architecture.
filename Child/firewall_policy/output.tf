output "fw_policy_ids" {
  value = { for k, v in azurerm_firewall_policy.fw_policy : k => v.id }
}
