resource "azurerm_resource_group" "main" {
  name     = local.names.resource_group
  location = var.location

  tags = merge(
    local.common_tags,
    {
      purpose = "portfolio"
    }
  )
}