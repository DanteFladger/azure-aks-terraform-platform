data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "main" {
  name                = "kv-aks-project-scus"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tenant_id           = data.azurerm_client_config.current.tenant_id

  sku_name = "standard"

  rbac_authorization_enabled = true

  soft_delete_retention_days = 14
  purge_protection_enabled   = false

  public_network_access_enabled = true

  tags = merge(
    local.common_tags,
    {
      purpose = "platform-secrets"
    }
  )
}