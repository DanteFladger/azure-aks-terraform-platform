# ADR 003 — Reserve Future Network Space Without Provisioning It

## Status
Accepted

## Decision

Reserve address space for future infrastructure without creating unused subnets.

Reserved ranges include:

- `10.20.2.0/24` — future ingress/application routing
- `10.20.4.x` — potential Azure Firewall networking

## Rationale

Planning the address space now reduces the risk of future renumbering while avoiding speculative Azure resources that currently serve no purpose.