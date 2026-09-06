# Section 1 — Terraform & Platform Foundation

## Objective

Establish a secure and reproducible Terraform management foundation before deploying more complex Azure infrastructure.

## Implemented

- Dedicated Terraform backend resource group: `rg-tfstate-project-scus`
- Azure Storage Account: `sttfstateaksscus01`
- Private `tfstate` Blob container
- AzureRM remote backend
- Microsoft Entra authentication
- `Storage Blob Data Contributor` RBAC assignment
- Blob public access disabled
- Shared Key access disabled
- HTTPS-only traffic
- Minimum TLS 1.2
- Blob versioning
- Blob soft delete — 14 days
- Container soft delete — 14 days
- Terraform version constraints
- AzureRM provider constraints
- `.terraform.lock.hcl`
- Git/GitHub repository
- Terraform-managed `rg-aks-project-scus`
- Shared variables and common tags

## Terraform Organization

The initial platform stack was separated into:

- `backend.tf` — remote Terraform state configuration
- `versions.tf` — Terraform and provider version requirements
- `providers.tf` — AzureRM provider configuration
- `main.tf` — primary resources
- `variables.tf` — configurable input values
- `locals.tf` — reusable internal values and common tags

Terraform reads all `.tf` files in the directory as one configuration; the file separation is primarily for maintainability.

## Remote State Design

Terraform state is stored remotely in Azure rather than on the development workstation.

State location:

`sttfstateaksscus01 / tfstate / 10-platform.tfstate`

The backend Resource Group is separate from `rg-aks-project-scus` so state infrastructure has a different lifecycle from the platform being managed.

This supports future destroy/rebuild exercises without placing Terraform's own state storage inside the normal platform teardown boundary.

## Authentication and RBAC

Backend access uses:

`Azure CLI → Microsoft Entra ID → Azure RBAC → Azure Blob Storage`

rather than Storage Account keys.

The signed-in identity was granted `Storage Blob Data Contributor` at the Storage Account scope.

This introduced the project's recurring authorization model:

- WHO — identity
- WHAT — role
- WHERE — scope

## State Protection

The backend was configured with:

- Blob versioning
- Blob soft delete
- Container soft delete
- 14-day retention

These controls provide recovery options if Terraform state is accidentally modified or deleted.

## Git and Repository Protection

The `.gitignore` excludes generated, local, state, plan, environment, and potentially sensitive files including:

- `.terraform/`
- `*.tfstate`
- `*.tfstate.*`
- `*.tfplan`
- `*.tfvars`
- `*.tfvars.json`
- Terraform crash logs
- Terraform override files
- `.DS_Store`
- `.venv/`
- Python cache files
- `.vscode/`

`.terraform.lock.hcl` is intentionally committed for reproducibility.

## Changes Made During Implementation

### Region

The project's primary region was finalized as:

`southcentralus`

with naming/tag abbreviation:

`scus`

### Saved Plan Naming

The first saved Terraform plan was named simply `tfplan`.

Because the repository already ignored `*.tfplan`, the convention was changed to descriptive filenames ending in `.tfplan`, such as:

`platform.tfplan`

This makes the files self-describing while automatically matching `.gitignore`.

### Variables and Locals Refactor

Initial hardcoded configuration values were moved into `variables.tf`.

Common tags were then assembled through `local.common_tags` in `locals.tf`.

The Resource Group now combines common tags with a resource-specific `purpose` value through Terraform's `merge()` function.

## Issues Encountered

### Incorrect Shell Resource Group Variable

During backend bootstrap, the Resource Group shell variable temporarily referenced the wrong Resource Group.

The value was corrected to `rg-tfstate-project-scus`, and the unintended Resource Group was checked before continuing.

### Terraform Configuration Typo

An early typo in the Terraform configuration was corrected before initialization.

### Invalid Azure Region

The first Terraform apply failed with:

`LocationNotAvailableForResourceGroup`

The configured region contained a typo.

Resolution:

1. Correct the region to `southcentralus`
2. Run `terraform fmt`
3. Run `terraform validate`
4. Discard the stale saved plan
5. Generate a new plan
6. Review and apply the corrected plan

This demonstrated that successful `terraform validate` does not guarantee that Azure will accept every configured value.

### Shell Command Continuation

Multiple Git commands were accidentally entered using trailing `\` characters.

Because `\` continues a single shell command rather than chaining commands, Git interpreted later arguments incorrectly.

The workflow was corrected by executing `git add`, `git commit`, and `git push` separately.

## Validation

Validation included:

- successful `terraform init`
- successful remote backend authentication
- successful Terraform apply
- `terraform state list`
- `terraform state show azurerm_resource_group.main`
- final `terraform plan`

Final result:

`No changes. Your infrastructure matches the configuration.`

## Security / Publication Note

Terraform resource IDs displayed in Terminal can expose the Azure subscription ID.

Original evidence can be retained privately, but subscription IDs should be redacted before screenshots are published.

## Result

Section 1 established the Terraform control plane used by every later section of the project.

The environment ended with Terraform configuration, remote state, Azure infrastructure, and Git/GitHub synchronized.