resource "azurerm_virtual_network" "main" {
  name                = "vnet-aks-project-${local.region_short}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = var.network.vnet_address_space

  tags = merge(
    local.common_tags,
    {
      purpose = "networking"
    }
  )
}

resource "azurerm_subnet" "aks_nodes" {
  name                 = "snet-aks-nodes-project-${local.region_short}"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.network.subnets.aks_nodes
}

resource "azurerm_subnet" "private_endpoints" {
  name                 = "snet-private-endpoints-project-${local.region_short}"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.network.subnets.private_endpoints
}