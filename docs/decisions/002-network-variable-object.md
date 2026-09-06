# ADR 002 — Group Network Configuration into a Terraform Object

## Status
Accepted

## Context

The initial network design defined VNet and subnet address ranges as separate top-level Terraform variables.

## Decision

Group the values into a single `network` object containing:

- `vnet_address_space`
- `subnets.aks_nodes`
- `subnets.private_endpoints`

## Rationale

The structure more closely mirrors the Azure network hierarchy, keeps related configuration together, and introduces Terraform object type validation without creating unnecessary abstraction.