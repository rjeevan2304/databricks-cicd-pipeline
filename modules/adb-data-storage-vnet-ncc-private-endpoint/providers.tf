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


# Configure the Microsoft Azure Provider
provider "azurerm" {
  # Subscription ID for Azure authentication
  subscription_id = var.azure_subscription_id
  # Enable features for the Azure Provider
  features {}

}

# Configure the Databricks Provider for account-level operations
provider "databricks" {
  # Create an alias for this provider instance to differentiate it from others
  alias = "accounts"

  # Host URL for the Databricks workspace or account
  host = var.databricks_host

  # Databricks account ID for authentication
  account_id = var.databricks_account_id

}

# Configure the Databricks Provider for workspace-level operations
provider "databricks" {
  # Create an alias for this provider instance to differentiate it from others
  alias = "workspace"

  # Host URL for the Databricks workspace
  host = azurerm_databricks_workspace.this.workspace_url

}

# Configure the AzAPI Provider for Azure resources
provider "azapi" {
  # More information on the authentication methods supported by
  # the AzApi Provider can be found here:
  # https://registry.terraform.io/providers/Azure/azapi/latest/docs

  # Subscription ID for Azure authentication
  subscription_id = var.azure_subscription_id

}
