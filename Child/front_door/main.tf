resource "azurerm_cdn_frontdoor_profile" "fd_profile" {
  for_each            = var.fd_profile
  name                = each.value.name
  resource_group_name = var.rg_names[each.value.rg_key]
  sku_name            = each.value.sku_name
  tags                = each.value.tags
}

resource "azurerm_cdn_frontdoor_endpoint" "fd_endpoint" {
  for_each                 = var.fd_endpoint
  name                     = each.value.name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.fd_profile[each.value.profile_key].id
  tags                     = each.value.tags
}

resource "azurerm_cdn_frontdoor_origin_group" "fd_origin_group" {
  for_each                 = var.fd_origin_group
  name                     = each.value.name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.fd_profile[each.value.profile_key].id
  session_affinity_enabled = each.value.session_affinity_enabled

  health_probe {
    interval_in_seconds = 30
    path                = each.value.health_probe_path
    protocol            = each.value.health_probe_protocol
    request_type        = "HEAD"
  }

  load_balancing {
    sample_size                        = 4
    successful_samples_required        = 2
    additional_latency_in_milliseconds = 50
  }
}

resource "azurerm_cdn_frontdoor_origin" "fd_origin" {
  for_each                       = var.fd_origin
  name                           = each.value.name
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.fd_origin_group[each.value.origin_group_key].id
  enabled                        = each.value.enabled
  certificate_name_check_enabled = false
  host_name                      = each.value.pip_key != null ? var.pip_ip_addresses[each.value.pip_key] : each.value.host_name
  http_port                      = each.value.http_port
  https_port                     = each.value.https_port
  origin_host_header             = each.value.pip_key != null ? var.pip_ip_addresses[each.value.pip_key] : each.value.host_name
  priority                       = each.value.priority
  weight                         = each.value.weight
}

resource "azurerm_cdn_frontdoor_route" "fd_route" {
  for_each                      = var.fd_route
  name                          = each.value.name
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.fd_endpoint[each.value.endpoint_key].id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.fd_origin_group[each.value.origin_group_key].id
  cdn_frontdoor_origin_ids      = [for k in each.value.origin_keys : azurerm_cdn_frontdoor_origin.fd_origin[k].id]
  supported_protocols           = ["Http", "Https"]
  patterns_to_match             = ["/*"]
  forwarding_protocol           = each.value.forwarding_protocol
  https_redirect_enabled        = each.value.https_redirect_enabled
  link_to_default_domain        = true
}

resource "azurerm_cdn_frontdoor_firewall_policy" "fd_waf" {
  for_each            = var.fd_waf
  name                = each.value.name
  resource_group_name = var.rg_names[each.value.rg_key]
  sku_name            = each.value.sku_name
  enabled             = true
  mode                = each.value.mode
  tags                = each.value.tags
}

resource "azurerm_cdn_frontdoor_security_policy" "fd_sec_policy" {
  for_each                 = var.fd_sec_policy
  name                     = each.value.name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.fd_profile[each.value.profile_key].id

  security_policies {
    firewall {
      cdn_frontdoor_firewall_policy_id = azurerm_cdn_frontdoor_firewall_policy.fd_waf[each.value.waf_key].id

      association {
        domain {
          cdn_frontdoor_domain_id = azurerm_cdn_frontdoor_endpoint.fd_endpoint[each.value.endpoint_key].id
        }
        patterns_to_match = ["/*"]
      }
    }
  }
}
