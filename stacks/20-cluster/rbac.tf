resource "azurerm_role_assignment" "aks_platform_subnet_network_contributor" {
  scope                = local.platform.aks_subnet_id
  role_definition_name = "Network Contributor"
  principal_id         = local.platform.aks_control_plane_identity_principal_id
}

resource "azurerm_role_assignment" "aks_admins_cluster_admin" {
  scope                = azurerm_kubernetes_cluster.main.id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = local.platform.aks_admin_group_object_id
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                            = local.platform.acr_id
  role_definition_name             = "AcrPull"
  principal_id                     = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
  skip_service_principal_aad_check = true
}

## GitHub OIDC Role Assignments ##
resource "azurerm_role_assignment" "github_deploy_aks_cluster_user" {
  scope                = azurerm_kubernetes_cluster.main.id
  role_definition_name = "Azure Kubernetes Service Cluster User Role"
  principal_id         = data.terraform_remote_state.platform.outputs.github_deploy_principal_id

  description = "Allow GitHub Actions to retrieve user credentials for the AKS cluster."
}

resource "azurerm_role_assignment" "github_deploy_portfolio_writer" {
  scope                = "${azurerm_kubernetes_cluster.main.id}/namespaces/portfolio"
  role_definition_name = "Azure Kubernetes Service RBAC Writer"
  principal_id         = data.terraform_remote_state.platform.outputs.github_deploy_principal_id

  description = "Allow GitHub Actions to deploy resources within the portfolio namespace."
}