resource "azurerm_network_interface" "nic" {
  for_each            = var.vm
  name                = "${each.value.name}-nic"
  resource_group_name = var.rg_names[each.value.rg_key]
  location            = var.rg_locations[each.value.rg_key]
  tags                = each.value.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_ids[each.value.subnet_key]
    private_ip_address_allocation = each.value.private_ip_address != null ? "Static" : "Dynamic"
    private_ip_address            = each.value.private_ip_address
  }
}

resource "azurerm_linux_virtual_machine" "vm" {
  for_each                        = var.vm
  name                            = each.value.name
  resource_group_name             = var.rg_names[each.value.rg_key]
  location                        = var.rg_locations[each.value.rg_key]
  size                            = each.value.size
  admin_username                  = each.value.admin_username
  admin_password                  = var.vm_admin_password
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.nic[each.key].id]
  tags                            = each.value.tags

  os_disk {
    name                 = "${each.value.name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = each.value.os_disk_type
  }

  source_image_reference {
    publisher = each.value.image_publisher
    offer     = each.value.image_offer
    sku       = each.value.image_sku
    version   = each.value.image_version
  }
}
