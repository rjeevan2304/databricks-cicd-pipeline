# Remote state in Azure Storage. The values are filled in by the pipeline at
# "terraform init" time (-backend-config=...), so the same code can use
# test.tfstate or prod.tfstate.
terraform {
  backend "azurerm" {}
}