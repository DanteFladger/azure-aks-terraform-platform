# ADR 005 — Azure RBAC for Key Vault Access

## Status
Accepted

## Decision

Use Azure RBAC authorization for Key Vault rather than legacy access policies.

Assign the application workload identity:

`Key Vault Secrets User`

at the individual Key Vault scope.

## Rationale

Azure RBAC provides a consistent authorization model across the platform.

Scoping the role directly to the Key Vault follows least privilege and avoids granting unnecessary Resource Group or subscription-level permissions.

The application requires secret read access but does not require administrative control of the Key Vault or other Azure resources.