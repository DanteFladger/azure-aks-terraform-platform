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

  tags = local.common_tags

  node_provisioning_profile {
    mode = "Manual"
  }

  default_node_pool {
    name                         = "system"
    vm_size                      = var.system_node_pool.vm_size
    node_count                   = var.system_node_pool.node_count
    zones                        = var.system_node_pool.zones
    vnet_subnet_id               = local.platform.aks_subnet_id
    type                         = "VirtualMachineScaleSets"
    node_public_ip_enabled       = false
    temporary_name_for_rotation  = "systemtmp"
    os_disk_type                 = "Ephemeral"
    os_disk_size_gb              = 64
    only_critical_addons_enabled = true

    upgrade_settings {
      drain_timeout_in_minutes      = 0
      max_surge                     = "10%"
      node_soak_duration_in_minutes = 0
    }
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

  azure_active_directory_role_based_access_control {
    tenant_id          = data.azurerm_client_config.current.tenant_id
    azure_rbac_enabled = true
  }

  api_server_access_profile {
    authorized_ip_ranges = var.api_server_authorized_ip_ranges
  }

}