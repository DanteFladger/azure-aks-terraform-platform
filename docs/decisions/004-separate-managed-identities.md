# ADR 004 — Separate Platform and Workload Managed Identities

## Status
Accepted

## Decision

Create separate user-assigned managed identities for the AKS platform and application workload:

- `id-aks-platform-project-scus`
- `id-cloud-demo-project-scus`

## Rationale

Platform infrastructure and application workloads have different permission requirements and lifecycles.

Separating the identities provides:

- clearer RBAC boundaries
- independent lifecycle management
- easier AKS destroy/rebuild exercises
- reduced risk of permission overlap
- preparation for AKS Workload Identity

The application identity will later federate with a Kubernetes ServiceAccount through the AKS OIDC issuer.