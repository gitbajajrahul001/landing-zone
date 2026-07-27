output "id" {
  value       = azurerm_container_registry.acr.id
  description = "Resource ID of the Container Registry."
}

output "name" {
  value       = azurerm_container_registry.acr.name
  description = "Name of the Container Registry."
}

output "login_server" {
  value       = azurerm_container_registry.acr.login_server
  description = "FQDN used for docker login / image push-pull (e.g. <name>.azurecr.io)."
}

output "admin_username" {
  value       = azurerm_container_registry.acr.admin_enabled ? azurerm_container_registry.acr.admin_username : null
  description = "Admin username. Null when admin_enabled = false."
}

output "admin_password" {
  value       = azurerm_container_registry.acr.admin_enabled ? azurerm_container_registry.acr.admin_password : null
  description = "Admin password. Null when admin_enabled = false. Treat as sensitive -- prefer AAD/managed identity auth over this in any shared workflow."
  sensitive   = true
}
