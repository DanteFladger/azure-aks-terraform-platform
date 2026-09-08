variable "location" {
  description = "Azure region used for the platform resources"
  type        = string
  default     = "southcentralus"
}

## Tags ##
variable "environment" {
  description = "Environment classification for the lab."
  type        = string
  default     = "lab"
}

variable "project" {
  description = "Project tag value."
  type        = string
  default     = "aks-platform"
}

variable "lifecycle_tag" {
  description = "Lifecycle classification for temporary lab resources."
  type        = string
  default     = "temporary"
}

## Networking Configurations ##
variable "network" {
  description = <<-EOT
        Network configuration for the AKS platform.

        - vnet_address_space: Address space assigned to the platform virtual network.
        - subnets.aks_nodes: Address space reserved for AKS nodes.
        - subnets.private_endpoints: Address space reserved for Azure Private Endpoints.
    EOT

  type = object({
    vnet_address_space = list(string)

    subnets = object({
      aks_nodes         = list(string)
      private_endpoints = list(string)
    })
  })

  default = {
    vnet_address_space = ["10.20.0.0/16"]

    subnets = {
      aks_nodes         = ["10.20.1.0/24"]
      private_endpoints = ["10.20.3.0/24"]
    }
  }
}

## Resource Instance Tracker(s) ##
variable "container_resource_instance" {
  description = "Sequence number for containers requiring an instance suffix"
  type        = number
  default     = 1
}

