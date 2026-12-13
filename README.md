This is a demo line

# Databricks CI/CD pipeline (dev → test → prod)

Terraform for an Azure Databricks workspace with secure storage connectivity (VNet injection,
NCC and private endpoints), deployed through a GitHub Actions pipeline.

Source: [`adb-data-storage-vnet-ncc-private-endpoint`](https://github.com/databricks/terraform-databricks-examples/tree/main/examples/adb-data-storage-vnet-ncc-private-endpoint)
from `databricks/terraform-databricks-examples` (Apache 2.0, see `LICENSE`).

## Branches

| Branch | Purpose |
|---|---|
| `dev/<name>` | One per change. Checks run on every push. |
| `test` | Default branch. Merges here deploy to the **test** environment and run the tests. |
| `prod` | Only receives pull requests from `test`. Deploys to **prod** after approval. |

## Pipeline

1. **dev/\*** → format, validate, lint and security scan (no Azure access needed)
2. **Pull request into `test`** → same checks, plus `terraform plan` against test
3. **Merge into `test`** → deploy to test, run tests, then open a pull request into `prod`
4. **Merge into `prod`** → plan, wait for approval, deploy the same code that passed in test

Azure login uses OIDC (no stored passwords). Every GitHub Action is pinned to a commit SHA.
