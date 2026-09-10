locals {
  platform = {
    resource_group_name           = data.terraform_remote_state.platform.outputs.resource_group_name
    location                      = data.terraform_remote_state.platform.outputs.location
    aks_subnet_id                 = data.terraform_remote_state.platform.outputs.aks_subnet_id
    aks_control_plane_identity_id = data.terraform_remote_state.platform.outputs.aks_control_plane_identity_id
    acr_id                        = data.terraform_remote_state.platform.outputs.acr_id
    acr_name                      = data.terraform_remote_state.platform.outputs.acr_name
    principal_id                  = data.terraform_remote_state.platform.outputs.aks_control_plane_identity_principal_id

  }

  region_short_map = {
    southcentralus = "scus"
    eastus2        = "eus2"
    centralus      = "cus"
  }

  region_short = local.region_short_map[local.platform.location]

  names = {
    aks_cluster             = "aks-platform-project-${local.region_short}"
    aks_node_resource_group = "rg-aks-nodes-project-${local.region_short}"
  }
}