resource "azurerm_user_assigned_identity" "github_deploy" {
  name                = "id-github-deploy-project-${local.region_short}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  tags = merge(
    local.common_tags,
    {
      purpose = "github-actions-deployment"
    }
  )
}

resource "azurerm_federated_identity_credential" "github_lab" {
  name                      = "github-lab"
  user_assigned_identity_id = azurerm_user_assigned_identity.github_deploy.id

  issuer   = "https://token.actions.githubusercontent.com"
  audience = ["api://AzureADTokenExchange"]
subject = "repo:DanteFladger@60399688/azure-aks-terraform-platform@1357886933:environment:lab"
}