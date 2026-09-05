resource "azurerm_resource_group" "main" {
  name     = "rg-aks-project-scus"
  location = "southcentralus"

  tags = {
    project     = "kubernetes"
    environment = "lab"
    region      = "scus"
    lifecycle   = "temporary"
    purpose     = "portfolio"
  }
}