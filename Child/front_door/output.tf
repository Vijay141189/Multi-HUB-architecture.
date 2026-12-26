output "fd_profile_ids" {
  value = { for k, v in azurerm_cdn_frontdoor_profile.fd_profile : k => v.id }
}

output "fd_endpoint_hostnames" {
  value = { for k, v in azurerm_cdn_frontdoor_endpoint.fd_endpoint : k => v.host_name }
}
