# Failure 002 — Terraform Network Object Validation

## Symptom

`terraform validate` returned:

`attribute "vnet_address_space" is required`

## Cause

The network object default contained:

`vnet_address_spce`

instead of:

`vnet_address_space`

## Resolution

Corrected the object attribute name and reran:

`terraform fmt`

`terraform validate`

## Lesson

Terraform's typed `object()` definition caught a configuration mismatch locally before a plan was generated or Azure was contacted.

## Validation

`terraform validate` completed successfully after the correction.