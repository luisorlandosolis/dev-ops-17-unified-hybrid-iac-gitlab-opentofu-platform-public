resource "azurerm_resource_group" "devops17" {
  name     = "rg-devops17-hybrid-iac"
  location = "East US"

  tags = {
    Project     = "dev-ops-17-unified-hybrid-iac-gitlab-opentofu-platform"
    ManagedBy   = "OpenTofu"
    Environment = "lab"
  }
}
