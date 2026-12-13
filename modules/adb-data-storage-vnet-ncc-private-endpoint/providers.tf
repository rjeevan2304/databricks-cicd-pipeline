# We strongly recommend using the required_providers block to set the
# Azure Provider source and version being used
terraform {
  required_providers {
    # Specify the Azure Provider and its source
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">=4.31.0"
    }

    # Specify the Databricks Provider and its source
    databricks = {
      source  = "databricks/databricks"
      version = ">=1.81.1"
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
