# ADR 001 — Azure Blob Storage for Terraform Remote State

## Status
Accepted

## Decision

Store Terraform state in a dedicated Azure Storage Account within `rg-tfstate-project-scus`.

Authenticate using Microsoft Entra ID and Azure RBAC rather than Storage Account keys.

## Rationale

Remote state provides:

- independence from the local workstation
- centralized state for future CI/CD
- Blob versioning and soft-delete recovery
- separation between Terraform management infrastructure and the platform lifecycle

The backend Resource Group remains outside the normal platform destruction boundary.