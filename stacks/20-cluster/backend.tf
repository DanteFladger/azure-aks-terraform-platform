terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate-project-scus"
    storage_account_name = "sttfstateaksscus01"
    container_name       = "tfstate"
    key                  = "20-cluster.tfstate"

    use_azuread_auth = true
    use_cli          = true
  }
}