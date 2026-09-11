locals {

  ## Tags
  common_tags = {
    project     = var.project
    environment = var.environment
    region      = local.region_short
    lifecycle   = var.lifecycle_tag
  }

  ## Region Mapping 
  region_short_map = {
    southcentralus = "scus"
    eastus2        = "eus2"
    centralus      = "cus"
  }

  region_short = local.region_short_map[var.location]

  resource_instance = format("%03d", var.container_resource_instance)

  names = {
    resource_group          = "rg-aks-project-${local.region_short}"
    virtual_network         = "vnet-aks-project-${local.region_short}"
    aks_subnet              = "snet-aks-nodes-project-${local.region_short}"
    private_endpoint_subnet = "snet-private-endpoints-project-${local.region_short}"
    aks_identity            = "id-aks-platform-project-${local.region_short}"
    workload_identity       = "id-cloud-demo-project-${local.region_short}"
    key_vault               = "kv-aks-project-${local.region_short}"
    aks_cluster             = "aks-platform-project-${local.region_short}"

    container_registry = format("craksproject%s%03d",
      local.region_short,
      var.container_resource_instance
    )
  }
}
