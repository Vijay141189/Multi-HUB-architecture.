resource "azurerm_application_gateway" "appgw" {
  for_each            = var.appgw
  name                = each.value.name
  resource_group_name = var.rg_names[each.value.rg_key]
  location            = var.rg_locations[each.value.rg_key]
  firewall_policy_id  = var.waf_ids[each.value.waf_key]
  tags                = each.value.tags

  sku {
    name     = each.value.sku_name
    tier     = each.value.sku_tier
    capacity = each.value.capacity
  }

  gateway_ip_configuration {
    name      = "${each.value.name}-gw-ipcfg"
    subnet_id = var.subnet_ids[each.value.subnet_key]
  }

  frontend_port {
    name = "http-port"
    port = 80
  }

  frontend_ip_configuration {
    name                 = "${each.value.name}-fe-ip"
    public_ip_address_id = var.pip_ids[each.value.pip_key]
  }

  backend_address_pool {
    name = "${each.value.name}-be-pool"
    ip_addresses = length(each.value.backend_vm_keys) > 0 ? (
      [for k in each.value.backend_vm_keys : var.vm_private_ips[k]]
    ) : each.value.backend_ip_addresses
  }

  backend_http_settings {
    name                  = "${each.value.name}-be-http"
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
  }

  http_listener {
    name                           = "${each.value.name}-listener"
    frontend_ip_configuration_name = "${each.value.name}-fe-ip"
    frontend_port_name             = "http-port"
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = "${each.value.name}-rule"
    priority                   = 100
    rule_type                  = "Basic"
    http_listener_name         = "${each.value.name}-listener"
    backend_address_pool_name  = "${each.value.name}-be-pool"
    backend_http_settings_name = "${each.value.name}-be-http"
  }
}
