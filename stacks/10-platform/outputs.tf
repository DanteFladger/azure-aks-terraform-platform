output "resource_group_name" {
  description = "Name of the resource group containing the shared platform resources."
  value       = azurerm_resource_group.main.name
}

output "location" {
  description = "Location of the resource group containing the shared platform resources."
  value       = azurerm_resource_group.main.location
}

output "acr_name" {
  description = "Name of the Azure Container Registry."
  value       = azurerm_container_registry.main.name
}


## ID Values ##
output "aks_control_plane_identity_principal_id" {
  description = "Microsoft Entra principal ID of the AKS control-plane managed identity."
  value       = azurerm_user_assigned_identity.aks_platform.principal_id
}

output "aks_admin_group_object_id" {
  description = "Microsoft Entra object ID of the AKS administrator group."
  value       = azuread_group.aks_admins.object_id
}

output "aks_control_plane_identity_id" {
  description = "ID of the user-assigned identity for the AKS control plane."
  value       = azurerm_user_assigned_identity.aks_platform.id
}

output "aks_subnet_id" {
  description = "ID of the subnet for AKS nodes."
  value       = azurerm_subnet.aks_nodes.id
}

output "acr_id" {
  description = "ID of the Azure Container Registry."
  value       = azurerm_container_registry.main.id
}

## GitHub OIDC Outputs ##
output "github_deploy_identity_id" {
  description = "Azure resource ID of the GitHub Actions deployment identity"
  value       = azurerm_user_assigned_identity.github_deploy.id
}

output "github_deploy_client_id" {
  description = "Client ID used by GitHub Actions to authenticate through OIDC"
  value       = azurerm_user_assigned_identity.github_deploy.client_id
}

output "github_deploy_principal_id" {
  description = "Principal ID used for Azure RBAC assignments"
  value       = azurerm_user_assigned_identity.github_deploy.principal_id
}