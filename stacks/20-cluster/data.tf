data "azurerm_client_config" "current" {}

data "terraform_remote_state" "platform" {
  backend = "azurerm"
  config = {
    resource_group_name  = "rg-tfstate-project-scus"
    storage_account_name = "sttfstateaksscus01"
    container_name       = "tfstate"
    key                  = "10-platform.tfstate"

    use_azuread_auth = true
    use_cli          = true
  }
}