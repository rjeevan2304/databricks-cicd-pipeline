# Prod environment values for examples/adb-data-storage-vnet-ncc-private-endpoint.
# This repo is public: names and IP ranges only, nothing secret.
# azure_subscription_id, databricks_account_id and principal_name are passed in
# by the pipeline from GitHub secrets (as TF_VAR_... environment variables).

# Workspace
azure_region         = "centralindia"
rg_name              = "rg-dbx-prod-cin"
name_prefix          = "dbx-prod"
dbfs_storage_account = "stproddbfsjeevan01"

# Network
cidr_block                            = "10.31.0.0/23"
private_subnets_cidr                  = "10.31.0.0/25"
public_subnets_cidr                   = "10.31.0.128/25"
pl_subnets_cidr                       = "10.31.1.0/27"
subnet_service_endpoints              = []
network_security_group_rules_required = "AllRules"
default_storage_firewall_enabled      = true
public_network_access_enabled         = true

# Databricks account and Unity Catalog
databricks_host      = "https://accounts.azuredatabricks.net"
databricks_metastore = "metastore_azure_centralindia"
databricks_catalog   = "catalog_prod"
catalog_privileges   = ["ALL_PRIVILEGES"]

# Data storage (Unity Catalog external location)
data_storage_account_rg     = "rg-dbx-data-prod-cin"
data_storage_account        = "stproddatajeevan01"
storage_account_allowed_ips = []

tags = {
  environment = "prod"
  owner       = "jeevan"
  managed_by  = "terraform"
}