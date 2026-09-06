# Failure 001 — Invalid Azure Resource Group Region

## Symptom

The first Terraform apply failed with:

`LocationNotAvailableForResourceGroup`

## Cause

The configured Azure region contained a typo instead of the intended:

`southcentralus`

## Resolution

1. Corrected the region
2. Ran `terraform fmt`
3. Ran `terraform validate`
4. Discarded the previous saved plan
5. Generated a new plan
6. Reviewed and applied the corrected plan

## Lesson

Terraform validation confirms configuration structure and provider compatibility, but Azure may still reject service-specific values.

A saved plan must also be regenerated whenever the underlying configuration changes.

## Validation

The corrected plan successfully created:

`rg-aks-project-scus`