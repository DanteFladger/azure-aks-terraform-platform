variable "kubernetes_version" {
  description = "Kubernetes version for the AKS cluster."
  type        = string
  default     = "1.36.3"
}

variable "system_node_pool" {
  description = "Configuration for the AKS system node pool."
  type = object({
    vm_size    = string
    node_count = number
    zones      = list(string)
  })
  default = {
    vm_size    = "Standard_D4ds_v7"
    node_count = 2
    zones      = ["2", "3"]
  }
}

variable "aks_node_pool" {
  description = "Configuration for the AKS application node pool."
  type = object({
    vm_size    = string
    node_count = number
    min_count  = number
    max_count  = number
    zones      = list(string)
  })
  default = {
    vm_size    = "Standard_D2ds_v7"
    node_count = 1
    min_count  = 1
    max_count  = 3
    zones      = ["2", "3"]
  }
}

variable "kubernetes_network" {
  description = "Kubernetes network configuration for the AKS cluster."

  type = object({
    pod_cidr     = string
    service_cidr = string
    dns_ip       = string
  })
  default = {
    pod_cidr     = "10.244.0.0/16"
    service_cidr = "10.21.0.0/16"
    dns_ip       = "10.21.0.10"
  }
}

variable "api_server_authorized_ip_ranges" {
  description = "Public IPv4 CIDR ranges permitted to reach the AKS API server."
  type        = list(string)

  validation {
    condition = (
      length(var.api_server_authorized_ip_ranges) > 0 &&
      alltrue([
        for cidr in var.api_server_authorized_ip_ranges :
        can(cidrnetmask(cidr))
      ])
    )
    error_message = "Provide at least one valid CIDR range for AKS API-seerver access."
  }
}