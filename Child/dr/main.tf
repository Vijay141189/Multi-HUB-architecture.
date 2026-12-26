resource "azurerm_recovery_services_vault" "rsv" {
  for_each                     = var.rsv
  name                         = each.value.name
  resource_group_name          = var.rg_names[each.value.rg_key]
  location                     = var.rg_locations[each.value.rg_key]
  sku                          = each.value.sku
  storage_mode_type            = each.value.storage_mode_type
  cross_region_restore_enabled = each.value.cross_region_restore_enabled
  soft_delete_enabled          = each.value.soft_delete_enabled
  tags                         = each.value.tags
}

resource "azurerm_backup_policy_vm" "backup_policy_vm" {
  for_each            = var.backup_policy_vm
  name                = each.value.name
  resource_group_name = var.rg_names[each.value.rg_key]
  recovery_vault_name = azurerm_recovery_services_vault.rsv[each.value.rsv_key].name
  timezone            = each.value.timezone

  backup {
    frequency = each.value.frequency
    time      = each.value.time
  }

  retention_daily {
    count = each.value.daily_retention_days
  }

  retention_weekly {
    count    = each.value.weekly_retention_weeks
    weekdays = ["Sunday"]
  }
}

resource "azurerm_backup_protected_vm" "backup_protected_vm" {
  for_each            = var.backup_protected_vm
  resource_group_name = var.rg_names[each.value.rg_key]
  recovery_vault_name = azurerm_recovery_services_vault.rsv[each.value.rsv_key].name
  source_vm_id        = var.vm_ids[each.value.vm_key]
  backup_policy_id    = azurerm_backup_policy_vm.backup_policy_vm[each.value.policy_key].id
}

resource "azurerm_site_recovery_fabric" "asr_fabric" {
  for_each            = var.asr_fabric
  name                = each.value.name
  resource_group_name = var.rg_names[each.value.rg_key]
  recovery_vault_name = azurerm_recovery_services_vault.rsv[each.value.rsv_key].name
  location            = each.value.location
}

resource "azurerm_site_recovery_protection_container" "asr_container" {
  for_each             = var.asr_container
  name                 = each.value.name
  resource_group_name  = var.rg_names[each.value.rg_key]
  recovery_vault_name  = azurerm_recovery_services_vault.rsv[each.value.rsv_key].name
  recovery_fabric_name = azurerm_site_recovery_fabric.asr_fabric[each.value.fabric_key].name
}

resource "azurerm_site_recovery_replication_policy" "asr_policy" {
  for_each                                             = var.asr_policy
  name                                                 = each.value.name
  resource_group_name                                  = var.rg_names[each.value.rg_key]
  recovery_vault_name                                  = azurerm_recovery_services_vault.rsv[each.value.rsv_key].name
  recovery_point_retention_in_minutes                  = each.value.recovery_point_retention_in_minutes
  application_consistent_snapshot_frequency_in_minutes = each.value.app_consistent_snapshot_minutes
}

resource "azurerm_site_recovery_protection_container_mapping" "asr_container_mapping" {
  for_each                                  = var.asr_container_mapping
  name                                      = each.value.name
  resource_group_name                       = var.rg_names[each.value.rg_key]
  recovery_vault_name                       = azurerm_recovery_services_vault.rsv[each.value.rsv_key].name
  recovery_fabric_name                      = azurerm_site_recovery_fabric.asr_fabric[each.value.source_fabric_key].name
  recovery_source_protection_container_name = azurerm_site_recovery_protection_container.asr_container[each.value.source_container_key].name
  recovery_target_protection_container_id   = azurerm_site_recovery_protection_container.asr_container[each.value.target_container_key].id
  recovery_replication_policy_id            = azurerm_site_recovery_replication_policy.asr_policy[each.value.policy_key].id
}

resource "azurerm_site_recovery_network_mapping" "asr_network_mapping" {
  for_each                    = var.asr_network_mapping
  name                        = each.value.name
  resource_group_name         = var.rg_names[each.value.rg_key]
  recovery_vault_name         = azurerm_recovery_services_vault.rsv[each.value.rsv_key].name
  source_recovery_fabric_name = azurerm_site_recovery_fabric.asr_fabric[each.value.source_fabric_key].name
  target_recovery_fabric_name = azurerm_site_recovery_fabric.asr_fabric[each.value.target_fabric_key].name
  source_network_id           = var.vnet_ids[each.value.source_vnet_key]
  target_network_id           = var.vnet_ids[each.value.target_vnet_key]
}

resource "azurerm_site_recovery_replicated_vm" "asr_replicated_vm" {
  for_each                                  = var.asr_replicated_vm
  name                                      = each.value.name
  resource_group_name                       = var.rg_names[each.value.rg_key]
  recovery_vault_name                       = azurerm_recovery_services_vault.rsv[each.value.rsv_key].name
  source_recovery_fabric_name               = azurerm_site_recovery_fabric.asr_fabric[each.value.source_fabric_key].name
  source_vm_id                              = var.vm_ids[each.value.vm_key]
  recovery_replication_policy_id            = azurerm_site_recovery_replication_policy.asr_policy[each.value.policy_key].id
  source_recovery_protection_container_name = azurerm_site_recovery_protection_container.asr_container[each.value.source_container_key].name
  target_resource_group_id                  = var.rg_ids[each.value.target_rg_key]
  target_recovery_fabric_id                 = azurerm_site_recovery_fabric.asr_fabric[each.value.target_fabric_key].id
  target_recovery_protection_container_id   = azurerm_site_recovery_protection_container.asr_container[each.value.target_container_key].id
  target_network_id                         = var.vnet_ids[each.value.target_vnet_key]

  managed_disk {
    disk_id                    = "${var.rg_ids[each.value.source_rg_key]}/providers/Microsoft.Compute/disks/${each.value.os_disk_name}"
    staging_storage_account_id = var.sa_ids[each.value.staging_sa_key]
    target_resource_group_id   = var.rg_ids[each.value.target_rg_key]
    target_disk_type           = each.value.target_disk_type
    target_replica_disk_type   = each.value.target_disk_type
  }

  network_interface {
    source_network_interface_id   = var.nic_ids[each.value.vm_key]
    target_subnet_name            = var.subnet_names[each.value.target_subnet_key]
    recovery_public_ip_address_id = null
  }

  depends_on = [
    azurerm_site_recovery_protection_container_mapping.asr_container_mapping,
    azurerm_site_recovery_network_mapping.asr_network_mapping
  ]
}
