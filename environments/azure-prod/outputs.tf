output "resource_group_id" {
  description = "ID of the Phase 1 smoke-test Resource Group"
  value       = azurerm_resource_group.smoke.id
}

output "resource_group_location" {
  description = "Region of the Phase 1 smoke-test Resource Group"
  value       = azurerm_resource_group.smoke.location
}
