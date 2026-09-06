# Section 2 — Azure Networking Foundation

## Objective

Build an expandable private network foundation for AKS and future private Azure service connectivity.

## Implemented

### Virtual Network

- Name: `vnet-aks-project-scus`
- Address space: `10.20.0.0/16`

### AKS Node Subnet

- Name: `snet-aks-nodes-project-scus`
- Address range: `10.20.1.0/24`

### Private Endpoint Subnet

- Name: `snet-private-endpoints-project-scus`
- Address range: `10.20.3.0/24`

## Address Plan

The broader network design reserves:

- `10.20.1.0/24` — AKS nodes
- `10.20.2.0/24` — future ingress/application routing
- `10.20.3.0/24` — Private Endpoints
- `10.20.4.x` — possible future Azure Firewall infrastructure

Planned Kubernetes ranges remain separate:

- Service CIDR: `10.21.0.0/16`
- Pod Overlay CIDR: `10.244.0.0/16`

The ranges are intentionally non-overlapping.

## Design Decisions

### Purpose-Based Subnets

AKS infrastructure and Private Endpoints use separate subnets rather than sharing one general-purpose subnet.

This prepares the environment for clearer routing, security controls, DNS configuration, Private Endpoints, and troubleshooting.

### Reserved but Not Provisioned

Future address space was reserved in the design without creating unused subnets.

`10.20.2.0/24` remains available for future ingress/application-routing infrastructure.

`10.20.4.x` remains available for a possible Azure Firewall implementation.

The project follows the principle:

> Design ahead, but provision resources when they have an actual requirement.

### Resource Group Placement

Networking remains in `rg-aks-project-scus`.

A dedicated networking Resource Group was considered unnecessary for the scale and lifecycle of this lab.

### Grouped Network Variable

The original design used separate Terraform variables for:

- VNet address space
- AKS subnet
- Private Endpoint subnet

This was refactored into:

`var.network`

with the hierarchy:

- `vnet_address_space`
- `subnets.aks_nodes`
- `subnets.private_endpoints`

This allows the Terraform configuration to mirror the logical Azure network hierarchy while introducing Terraform's strongly typed `object()` configuration.

## Terraform Resources

Networking is defined in `network.tf` using:

- `azurerm_virtual_network.main`
- `azurerm_subnet.aks_nodes`
- `azurerm_subnet.private_endpoints`

References to the Resource Group and VNet create implicit Terraform dependencies.

The resulting graph is:

Resource Group  
→ Virtual Network  
→ AKS subnet + Private Endpoint subnet

During deployment, Terraform created the VNet first and then created both independent subnets in parallel.

## Issues Encountered

### Network Object Attribute Typo

The initial object default contained:

`vnet_address_spce`

instead of:

`vnet_address_space`

Terraform returned:

`attribute "vnet_address_space" is required`

The issue was detected by `terraform validate` before an Azure API request occurred.

This provided a practical example of Terraform object type validation.

### Git Diff Review Cleanup

`git diff --cached` exposed minor formatting issues before commit, including:

- an unintended trailing character in documentation text
- a file missing a final newline

These were corrected before committing.

This reinforced staged-diff review as part of the Git workflow.

### Git Pager Behavior

`git diff --cached` opened through the `less` pager.

The workflow clarified:

- `q` — quit
- `Space` — next page
- `b` — previous page
- `Ctrl+Z` — suspend rather than exit

## Deployment

The established Terraform lifecycle was used:

1. `terraform fmt`
2. `terraform validate`
3. `terraform plan`
4. review
5. save `network.tfplan`
6. apply the reviewed plan

Terraform reported:

`3 added, 0 changed, 0 destroyed`

## State Validation

`terraform state list` confirmed:

- `azurerm_resource_group.main`
- `azurerm_virtual_network.main`
- `azurerm_subnet.aks_nodes`
- `azurerm_subnet.private_endpoints`

`terraform state show` was used to inspect individual network resources.

## Documentation Improvements

A documentation structure was introduced:

`docs/`
- `README.md`
- `decisions/`
- `failures/`
- `terraform/`

`terraform-docs` was installed and used to generate:

`docs/terraform/10-platform.md`

This automatically documents the current platform stack, including providers, resources, variables, types, defaults, and descriptions.

## Validation

The networking configuration was verified through:

- Terraform state
- Azure Portal
- Git
- final Terraform plan

Final Terraform result:

`No changes. Your infrastructure matches the configuration.`

Final Git state:

`nothing to commit, working tree clean`

## Security / Publication Note

Terraform plan and apply output can contain the full Azure subscription ID inside Azure resource IDs.

Public screenshots should therefore be sanitized before publication.

## Result

Section 2 established the private network substrate required for the future AKS cluster and private Azure service connectivity while preserving room for later networking and security enhancements.