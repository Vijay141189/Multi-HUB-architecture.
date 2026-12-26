terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  # Production remote state backend (uncomment and configure before production apply)
  # backend "azurerm" {
  #   resource_group_name  = "rg-tfstate"
  #   storage_account_name = "sttfstatemultihub"
  #   container_name       = "tfstate"
  #   key                  = "multi-hub-prod.tfstate"
  # }
}

# Default provider (single-subscription mode for lab/testing)
provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
  }
  subscription_id = var.subscription_id
}

# Multi-Subscription Enterprise Mode:
# Uncomment aliases below and pass `providers = { azurerm = azurerm.<alias> }`
# to each module call in main.tf when deploying across separate subscriptions.
#
# provider "azurerm" {
#   alias           = "connectivity"
#   subscription_id = var.connectivity_subscription_id
#   features {}
# }
# provider "azurerm" {
#   alias           = "management"
#   subscription_id = var.management_subscription_id
#   features {}
# }
# provider "azurerm" {
#   alias           = "identity"
#   subscription_id = var.identity_subscription_id
#   features {}
# }
# provider "azurerm" {
#   alias           = "app1_prod"
#   subscription_id = var.app1_prod_subscription_id
#   features {}
# }
# provider "azurerm" {
#   alias           = "app1_dev"
#   subscription_id = var.app1_dev_subscription_id
#   features {}
# }
# provider "azurerm" {
#   alias           = "app1_dr"
#   subscription_id = var.app1_dr_subscription_id
#   features {}
# }
# provider "azurerm" {
#   alias           = "app2_prod"
#   subscription_id = var.app2_prod_subscription_id
#   features {}
# }
