# We strongly recommend using the required_providers block to set the
# Azure Provider source and version being used
terraform {
  # Terraform CLI 1.9 or newer, but not a future 2.x with breaking changes
  required_version = ">= 1.9, < 2.0"

  required_providers {
    # Specify the Azure Provider and its source
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.31" # 4.31 or newer, below 5.0 (5.x removed arguments this module uses)
    }

    # Specify the Databricks Provider and its source
    databricks = {
      source  = "databricks/databricks"
      version = "~> 1.81" # 1.81 or newer, below 2.0
    }
    # Specify the AzAPI Provider and its source, along with a specific version
    azapi = {
      source  = "Azure/azapi"
      version = "2.0.1"
    }
  }
}

# Provider settings (azurerm, databricks, azapi) are configured inside the module,
# in modules/adb-data-storage-vnet-ncc-private-endpoint/providers.tf.
# The copies that used to be here pointed at azurerm_databricks_workspace.this,
# which only exists inside the module, so terraform validate failed.
