## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9.0, < 2.0.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~>5.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 5.4.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_resource_group.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [azurerm_subnet.aks_nodes](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) | resource |
| [azurerm_subnet.private_endpoints](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) | resource |
| [azurerm_virtual_network.main](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment classification for the lab. | `string` | `"lab"` | no |
| <a name="input_lifecycle_tag"></a> [lifecycle\_tag](#input\_lifecycle\_tag) | Lifecycle classification for temporary lab resources. | `string` | `"temporary"` | no |
| <a name="input_location"></a> [location](#input\_location) | Azure region used for the platform resources | `string` | `"southcentralus"` | no |
| <a name="input_network"></a> [network](#input\_network) | Network configuration for the AKS platform.<br/><br/>- vnet\_address\_space: Address space assigned to the platform virtual network.<br/>- subnets.aks\_nodes: Address space reserved for AKS nodes.<br/>- subnets.private\_endpoints: Address space reserved for Azure Private Endpoints. | <pre>object({<br/>    vnet_address_space = list(string)<br/><br/>    subnets = object({<br/>      aks_nodes         = list(string)<br/>      private_endpoints = list(string)<br/>    })<br/>  })</pre> | <pre>{<br/>  "subnets": {<br/>    "aks_nodes": [<br/>      "10.20.1.0/24"<br/>    ],<br/>    "private_endpoints": [<br/>      "10.20.3.0/24"<br/>    ]<br/>  },<br/>  "vnet_address_space": [<br/>    "10.20.0.0/16"<br/>  ]<br/>}</pre> | no |
| <a name="input_project"></a> [project](#input\_project) | Project tag value. | `string` | `"kubernetes"` | no |
| <a name="input_region_abbreviation"></a> [region\_abbreviation](#input\_region\_abbreviation) | Short region code used in resource naming and tags. | `string` | `"scus"` | no |

## Outputs

No outputs.
