resource "azurerm_kubernetes_cluster_node_pool" "aks" {
  name                  = "aks"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.main.id

  vm_size              = var.aks_node_pool.vm_size
  orchestrator_version = var.kubernetes_version
  mode                 = "User"

  node_count           = var.aks_node_pool.node_count
  auto_scaling_enabled = true
  min_count            = var.aks_node_pool.min_count
  max_count            = var.aks_node_pool.max_count

  zones                  = var.aks_node_pool.zones
  vnet_subnet_id         = local.platform.aks_subnet_id
  node_public_ip_enabled = false

  os_disk_type    = "Ephemeral"
  os_disk_size_gb = 64

  node_labels = {
    workload = "applications"
  }

  lifecycle {
    ignore_changes = [
      node_count
    ]
  }

  upgrade_settings {
    drain_timeout_in_minutes      = 0
    max_surge                     = "10%"
    node_soak_duration_in_minutes = 0
  }
}
