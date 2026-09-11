data "azuread_client_config" "current" {}

resource "azuread_group" "aks_admins" {
  display_name            = "grp-aks-admins-lab"
  description             = "Microsoft Entra administrators for the AKS platform lab"
  security_enabled        = true
  prevent_duplicate_names = true

  owners  = [data.azuread_client_config.current.object_id]
  members = [data.azuread_client_config.current.object_id]
}