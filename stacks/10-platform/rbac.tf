resource "azurerm_role_assignment" "cloud_demo_key_vault_secrets_user" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.cloud_demo.principal_id

  description = "Allow the cloud demo workload identity to read key Vault secrets."
}

resource "azurerm_role_assignment" "github_deploy_acr_push" {
  scope                = azurerm_container_registry.main.id
  role_definition_name = "AcrPush"
  principal_id         = azurerm_user_assigned_identity.github_deploy.principal_id

  description = "Allow GitHub Actions to push and pull application images in ACR."
}