resource "azurerm_user_assigned_identity" "aks_platform" {
  name                = local.names.aks_identity
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  tags = merge(
    local.common_tags,
    {
      purpose = "aks-platform-identity"
    }
  )
}

resource "azurerm_user_assigned_identity" "cloud_demo" {
  name                = local.names.workload_identity
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  tags = merge(
    local.common_tags,
    {
      purpose = "workload-identity"
    }
  )
}
