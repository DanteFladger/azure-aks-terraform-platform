# Failure 003 — AzureRM v5 Key Vault RBAC Schema Change

## Symptom

Terraform validation reported:

- `rbac_authorization_enabled` was required
- `enable_rbac_authorization` was unsupported

## Cause

The Key Vault configuration used an argument from an older AzureRM provider schema.

The project uses AzureRM v5, where the expected argument is:

`rbac_authorization_enabled`

## Resolution

Replaced:

`enable_rbac_authorization = true`

with:

`rbac_authorization_enabled = true`

and reran:

`terraform fmt`

`terraform validate`

`terraform plan`

## Lesson

Terraform examples must be evaluated against the provider version actually installed by the project.

Provider schema changes are one reason the project pins provider versions and commits `.terraform.lock.hcl`.