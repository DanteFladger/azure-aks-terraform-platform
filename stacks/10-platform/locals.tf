locals {
  common_tags = {
    project     = var.project
    environment = var.environment
    region      = var.region_abbreviation
    lifecycle   = var.lifecycle_tag
  }
}
