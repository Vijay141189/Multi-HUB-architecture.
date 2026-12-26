output "waf_ids" {
  value = { for k, v in azurerm_web_application_firewall_policy.waf : k => v.id }
}
