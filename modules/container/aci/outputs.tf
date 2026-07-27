output "container_group_id" {
  description = "The ID of the Container Group."
  value       = azurerm_container_group.aci.id
}

output "ip_address" {
  description = "The IP address assigned to the container group."
  value       = azurerm_container_group.aci.ip_address
}

output "fqdn" {
  description = "The FQDN of the container group (if dns_name_label was set)."
  value       = azurerm_container_group.aci.fqdn
}

