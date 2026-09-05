variable "location" {
  description = "Azure region used for the platform resources"
  type        = string
  default     = "southcentralus"
}

variable "region_abbreviation" {
  description = "Short region code used in resource naming and tags."
  type        = string
  default     = "scus"
}

variable "environment" {
  description = "Environment classification for the lab."
  type        = string
  default     = "lab"
}

variable "project" {
  description = "Project tag value."
  type        = string
  default     = "kubernetes"
}

variable "lifecycle_tag" {
  description = "Lifecycle classification for temporary lab resources."
  type        = string
  default     = "temporary"
}