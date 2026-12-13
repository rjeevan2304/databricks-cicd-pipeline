#!/usr/bin/env bash
# Checks run right after a deployment, against the real Azure resources.
# Usage: tests/verify-infra.sh envs/test.tfvars
# Needs the Azure CLI already logged in (the pipeline does this with OIDC) and curl.
set -euo pipefail

TFVARS="$1"

# Read a quoted string value from the tfvars file, e.g. val rg_name -> rg-dbx-test-cin
val() { sed -nE "s/^$1[[:space:]]*=[[:space:]]*\"([^\"]*)\".*/\1/p" "$TFVARS"; }

RG=$(val rg_name)
PREFIX=$(val name_prefix)
DATA_RG=$(val data_storage_account_rg)
DATA_SA=$(val data_storage_account)
DBFS_SA=$(val dbfs_storage_account)
WORKSPACE="${PREFIX}-workspace"
MANAGED_RG="${PREFIX}-mrg"

FAILED=0
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; FAILED=1; }

# 1. The workspace finished deploying
state=$(az resource show -g "$RG" -n "$WORKSPACE" \
  --resource-type Microsoft.Databricks/workspaces \
  --query properties.provisioningState -o tsv)
if [[ "$state" == "Succeeded" ]]; then
  pass "Workspace $WORKSPACE is provisioned"
else
  fail "Workspace $WORKSPACE provisioning state is '$state'"
fi

# 2 and 3. A storage account blocks public traffic and all its private endpoints are approved
check_storage() {
  local rg=$1 sa=$2 label=$3 action statuses total approved

  action=$(az storage account show -g "$rg" -n "$sa" --query networkRuleSet.defaultAction -o tsv)
  if [[ "$action" == "Deny" ]]; then
    pass "$label: firewall denies traffic by default"
  else
    fail "$label: firewall default action is '$action', expected Deny"
  fi

  # Expect 4: dfs + blob from the workspace VNet, dfs + blob from serverless (NCC)
  statuses=$(az storage account show -g "$rg" -n "$sa" \
    --query "privateEndpointConnections[].privateLinkServiceConnectionState.status" -o tsv)
  total=$(grep -c . <<<"$statuses" || true)
  approved=$(grep -c '^Approved$' <<<"$statuses" || true)
  if [[ "$total" -ge 4 && "$approved" -eq "$total" ]]; then
    pass "$label: all $total private endpoint connections approved"
  else
    fail "$label: $approved of $total private endpoint connections approved (expected at least 4, all approved)"
  fi
}
check_storage "$DATA_RG" "$DATA_SA" "Data storage ($DATA_SA)"
check_storage "$MANAGED_RG" "$DBFS_SA" "Workspace storage ($DBFS_SA)"

# 4. A request from the internet (this GitHub runner) is stopped by the firewall
code=$(curl -s -o /tmp/storage-response.xml -w '%{http_code}' \
  "https://${DATA_SA}.blob.core.windows.net/container?restype=container&comp=list")
if [[ "$code" == "403" ]] && grep -q "AuthorizationFailure" /tmp/storage-response.xml; then
  pass "Data storage: request from the internet blocked (HTTP 403 AuthorizationFailure)"
else
  fail "Data storage: request from the internet returned HTTP $code"
  cat /tmp/storage-response.xml || true
fi

exit "$FAILED"