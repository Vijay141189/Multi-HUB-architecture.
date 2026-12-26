output "vpn_gw_ids" {
  value = { for k, v in azurerm_virtual_network_gateway.vpn_gw : k => v.id }
}
