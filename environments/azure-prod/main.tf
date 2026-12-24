resource "azurerm_resource_group" "smoke" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    project     = "dev-ops-17"
    stack       = "finops-15.5"
    environment = var.environment
    managed_by  = "opentofu-gitlab-ci"
  }
}
