resource "azurerm_kubernetes_cluster" "main" {
  name                = local.names.aks_cluster
  location            = local.platform.location
  resource_group_name = local.platform.resource_group_name

  node_resource_group = local.names.aks_node_resource_group
  dns_prefix          = local.names.aks_cluster
  kubernetes_version  = var.kubernetes_version

  sku_tier = "Free"

  private_cluster_enabled           = false
  local_account_disabled            = false
  role_based_access_control_enabled = true

  oidc_issuer_enabled       = true
  workload_identity_enabled = true
  run_command_enabled       = true

  node_provisioning_profile {
    mode = "Manual"
  }

  default_node_pool {
    name                        = "system"
    vm_size                     = var.aks_node_pool.vm_size
    node_count                  = var.aks_node_pool.node_count
    zones                       = var.aks_node_pool.zones
    vnet_subnet_id              = local.platform.aks_subnet_id
    type                        = "VirtualMachineScaleSets"
    node_public_ip_enabled      = false
    temporary_name_for_rotation = "systemtmp"
  }

  identity {
    type = "UserAssigned"

    identity_ids = [
      local.platform.aks_control_plane_identity_id
    ]
  }

  depends_on = [
    azurerm_role_assignment.aks_platform_subnet_network_contributor
  ]
}
