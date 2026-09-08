# Failure 004 — Key Vault RBAC Assignment and Terraform State Reconciliation

## Initial Symptom

Terraform failed to locate the intended Azure role because the role name was misspelled.

The correct built-in role is:

`Key Vault Secrets User`

## Second Symptom

After correcting the role name, Azure returned:

`409 Conflict`

`RoleAssignmentExists`

## Investigation

`terraform state list` showed that Terraform tracked:

- the Key Vault
- both managed identities

but did not track:

`azurerm_role_assignment.cloud_demo_key_vault_secrets_user`

Azure CLI confirmed that the correct role assignment already existed at the Key Vault scope.

## Resolution

The existing Azure role assignment was identified and imported into Terraform state using:

`terraform import`

The first import attempt failed because the shell variable containing the role assignment ID was empty.

The Azure CLI result was then explicitly assigned to `ROLE_ASSIGNMENT_ID`, verified, and passed to Terraform.

## Validation

`terraform state show azurerm_role_assignment.cloud_demo_key_vault_secrets_user`

confirmed:

- Role: `Key Vault Secrets User`
- Principal Type: `ServicePrincipal`
- Scope: `kv-aks-project-scus`

A final Terraform plan returned:

`No changes. Your infrastructure matches the configuration.`

## Lessons

- Terraform configuration validity does not guarantee an Azure role name exists.
- Existing Azure resources are not necessarily present in Terraform state.
- A `409 RoleAssignmentExists` error should trigger state investigation before resource deletion.
- `terraform import` can reconcile an existing resource into Terraform ownership.
- Shell command output must be explicitly captured before it can be passed through a variable.