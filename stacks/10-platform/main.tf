resource "azurerm_resource_group" "main" {
  name     = "rg-aks-project-${local.region_short}"
  location = var.location

  tags = merge(
    local.common_tags,
    {
      purpose = "portfolio"
    }
  )
}