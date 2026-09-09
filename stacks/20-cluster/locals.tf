locals {
  platform = {
    resource_group_name           = data.terraform_remote_state.platform.outputs.resource_group_name
    location                      = data.terraform_remote_state.platform.outputs.location
    aks_subnet_id                 = data.terraform_remote_state.platform.outputs.aks_subnet_id
    aks_control_plane_identity_id = data.terraform_remote_state.platform.outputs.aks_control_plane_identity_id
    acr_id                        = data.terraform_remote_state.platform.outputs.acr_id
    arc_name                      = data.terraform_remote_state.platform.outputs.acr_name
  }
} 