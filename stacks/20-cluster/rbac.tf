resource "azurerm_role_assignment" "aks_platform_subnet_network_contributor" {
  scope                = local.platform.aks_subnet_id
  role_definition_name = "Network Contributor"
  principal_id         = local.platform.principal_id
}