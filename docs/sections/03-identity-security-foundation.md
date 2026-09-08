# Section 3 — Identity & Security Foundation

## Objective

Establish the Azure identity, secrets-management, and authorization foundation required by the future AKS platform and application workloads.

The primary goals were to:

- avoid application credentials stored as long-lived secrets
- separate platform and application identities
- use Azure RBAC for Key Vault authorization
- apply least-privilege permissions
- prepare for AKS Workload Identity
- maintain identities independently from the AKS cluster lifecycle

---

## Implemented Resources

### AKS Platform Identity

Name:

`id-aks-platform-project-scus`

Terraform resource:

`azurerm_user_assigned_identity.aks_platform`

Purpose:

Provide a dedicated user-assigned managed identity for future AKS platform/control-plane responsibilities.

This identity is intentionally separate from the application workload identity.

---

### Application Workload Identity

Name:

`id-cloud-demo-project-scus`

Terraform resource:

`azurerm_user_assigned_identity.cloud_demo`

Purpose:

Provide the Azure identity that the Flask application will eventually use through AKS Workload Identity.

The future authentication path will be:

Kubernetes Pod  
→ Kubernetes ServiceAccount  
→ AKS OIDC issuer  
→ Federated Credential  
→ `id-cloud-demo-project-scus`  
→ Azure RBAC  
→ Key Vault / Azure Storage

The federation portion cannot be completed until the AKS cluster and its OIDC issuer exist, so that work is intentionally deferred until the cluster section.

---

## Why User-Assigned Managed Identities

User-assigned managed identities were selected instead of tying identity lifecycle directly to AKS.

This provides:

- identity lifecycle independent from the cluster
- explicit and inspectable Azure RBAC assignments
- easier destroy/rebuild exercises
- clearer separation between platform and workload responsibilities
- no requirement for long-lived client secrets

The project currently separates identity responsibilities as:

`id-aks-platform-project-scus`
→ AKS platform responsibilities

`id-cloud-demo-project-scus`
→ application workload access to Azure services

---

# Azure Key Vault

## Key Vault

Name:

`kv-aks-project-scus`

Terraform resource:

`azurerm_key_vault.main`

The Key Vault was configured with:

- Standard SKU
- Azure RBAC authorization
- 14-day soft-delete retention
- public network access enabled during the current build stage
- purge protection disabled for the temporary lab lifecycle

The authenticated Azure tenant is retrieved through:

`data.azurerm_client_config.current`

rather than hardcoding the tenant ID into the Terraform configuration.

---

## Key Vault Global Naming Requirement

Azure Key Vault names must be globally unique.

This differs from resources such as VNets, whose names only need to be unique within their relevant Azure scope.

A Key Vault name becomes part of its Azure service DNS name:

`<vault-name>.vault.azure.net`

Therefore another Azure customer can prevent a desired Key Vault name from being used even if they are in a completely unrelated subscription or tenant.

Before deployment, name availability was checked using:

`az keyvault check-name --name kv-aks-project-scus`

This added an important distinction to the project's naming strategy:

- some Azure resource names are scoped locally
- some service names participate in globally shared namespaces

---

## Key Vault Authorization Model

The vault uses:

`rbac_authorization_enabled = true`

rather than legacy Key Vault access policies.

Authorization therefore follows the Azure RBAC model used throughout the project:

WHO  
→ identity

WHAT  
→ role

WHERE  
→ scope

For this implementation:

WHO  
→ `id-cloud-demo-project-scus`

WHAT  
→ `Key Vault Secrets User`

WHERE  
→ `kv-aks-project-scus`

---

# Least-Privilege RBAC

Terraform resource:

`azurerm_role_assignment.cloud_demo_key_vault_secrets_user`

Role:

`Key Vault Secrets User`

Principal:

`id-cloud-demo-project-scus`

Scope:

`kv-aks-project-scus`

The assignment is intentionally scoped to the individual Key Vault rather than:

- the Resource Group
- the subscription
- a broader management scope

The application identity does not need Contributor permissions or administrative control over Azure resources.

Its current requirement is only to read secrets required by the workload.

This demonstrates the project's least-privilege approach:

Grant only the permission required, to the identity that requires it, at the smallest practical scope.

---

# Lab Security Decisions

## Purge Protection

`purge_protection_enabled = false`

This is an intentional lab lifecycle decision.

Purge protection would be desirable for production secrets because it protects a deleted vault from being permanently purged during the protection period.

For this temporary platform lab, however, permanent protection would interfere with planned destroy/rebuild exercises and rapid cleanup.

This should be treated as a lab compromise rather than a production recommendation.

---

## Public Network Access

`public_network_access_enabled = true`

The Key Vault currently remains reachable through its public service endpoint while still requiring authenticated and authorized access.

Private Endpoint connectivity is planned later using:

`snet-private-endpoints-project-scus`

Public network access was not disabled prematurely because the private access path has not yet been implemented.

The intended progression is:

Current stage  
→ authenticated public endpoint

Later stage  
→ Private Endpoint / Private DNS  
→ restricted network exposure

---

# Issues and Troubleshooting

## AzureRM v5 Key Vault RBAC Argument Change

The initial Key Vault configuration used:

`enable_rbac_authorization = true`

Terraform validation returned:

`Missing required argument`

for:

`rbac_authorization_enabled`

and also reported:

`enable_rbac_authorization`

as unsupported.

The AzureRM v5 provider expects:

`rbac_authorization_enabled = true`

The configuration was updated and validation then succeeded.

### Lesson

Terraform examples written for older provider versions may no longer match the schema of the provider installed by the project.

The provider version actually in use is authoritative.

This reinforced the importance of:

- provider version constraints
- `.terraform.lock.hcl`
- reading Terraform validation errors carefully
- checking version-specific provider documentation

---

## Invalid Azure RBAC Role Name

The first RBAC apply attempted to use an incorrectly spelled role name.

Azure returned an error indicating that the requested role definition could not be found.

The correct built-in role is:

`Key Vault Secrets User`

### Lesson

`terraform validate` could confirm that `role_definition_name` contained a valid string, but it could not confirm locally that a role with that exact name existed in Azure.

This demonstrated another validation boundary:

`terraform validate`
→ Terraform configuration validity

Azure/provider lookup
→ whether the referenced Azure object actually exists

---

## Role Assignment Already Existed

After correcting the role name, Terraform attempted to create the role assignment and Azure returned:

`409 Conflict`

with:

`RoleAssignmentExists`

Terraform state was inspected using:

`terraform state list`

The Key Vault and managed identities were present, but:

`azurerm_role_assignment.cloud_demo_key_vault_secrets_user`

was not.

Azure therefore had the role assignment while Terraform state did not.

### Resolution

The existing Azure role assignment was identified using Azure CLI.

The Key Vault resource ID was retrieved.

The workload identity Principal ID was retrieved.

The matching `Key Vault Secrets User` assignment was located.

Instead of deleting the existing Azure assignment, it was reconciled into Terraform using:

`terraform import`

After import, Terraform state successfully contained:

`azurerm_role_assignment.cloud_demo_key_vault_secrets_user`

### Lesson

An Azure resource existing does not automatically mean Terraform knows about it.

When Azure contains the correct resource but Terraform state does not, the appropriate response may be state reconciliation rather than deletion and recreation.

---

## Empty Import ID

During the first import attempt, the Azure CLI successfully located the role assignment, but the returned ID had not yet been stored in the shell variable:

`ROLE_ASSIGNMENT_ID`

Terraform therefore received an empty string and returned:

`the Role Assignment ID is an empty string`

The variable was then populated from the Azure CLI query before rerunning the import.

### Lesson

Shell variables exist independently from command output.

Seeing a value printed in the Terminal does not automatically assign that value to a shell variable.

The required workflow was:

Azure CLI query  
→ capture output in variable  
→ verify variable  
→ pass variable to Terraform

---

# Terraform State Validation

After reconciliation, Terraform state contained:

- `data.azurerm_client_config.current`
- `azurerm_key_vault.main`
- `azurerm_resource_group.main`
- `azurerm_role_assignment.cloud_demo_key_vault_secrets_user`
- `azurerm_subnet.aks_nodes`
- `azurerm_subnet.private_endpoints`
- `azurerm_user_assigned_identity.aks_platform`
- `azurerm_user_assigned_identity.cloud_demo`
- `azurerm_virtual_network.main`

The imported role assignment was inspected with:

`terraform state show azurerm_role_assignment.cloud_demo_key_vault_secrets_user`

This confirmed:

- Principal Type: `ServicePrincipal`
- Role: `Key Vault Secrets User`
- Scope: `kv-aks-project-scus`

---

# Final Validation

The section concluded with:

`terraform plan`

returning:

`No changes. Your infrastructure matches the configuration.`

This confirmed alignment between:

Terraform configuration  
= Terraform remote state  
= Azure infrastructure

---

# Security / Publication Notes

Terraform state and Azure CLI output can expose:

- subscription IDs
- tenant IDs
- managed identity Principal IDs
- client IDs
- role assignment IDs
- Azure resource IDs

Original screenshots may be retained privately as project evidence.

Public screenshots used in GitHub, LinkedIn, or the portfolio should redact unnecessary identifiers while preserving:

- resource names
- role names
- high-level configuration
- Terraform validation results

---

# Result

Section 3 established the identity and authorization foundation for the cloud-native platform.

The environment now has:

- separate platform and application identities
- Azure Key Vault
- Azure RBAC authorization
- least-privilege secret access
- recoverable Terraform ownership of the RBAC assignment
- no long-lived application credential requirement

The platform is now ready for Azure Container Registry and AKS deployment.

AKS Workload Identity federation will be completed after the cluster's OIDC issuer becomes available.