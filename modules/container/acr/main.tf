resource "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.sku

  admin_enabled                  = var.admin_enabled
  public_network_access_enabled  = var.public_network_access_enabled
  anonymous_pull_enabled         = var.anonymous_pull_enabled
  network_rule_bypass_option     = var.network_rule_bypass_option
  data_endpoint_enabled          = var.data_endpoint_enabled

  # quarantine_policy_enabled = var.quarantine_policy_enabled
  # trust_policy_enabled      = var.trust_policy_enabled
  # retention_policy_in_days  = var.retention_policy_in_days
  # export_policy_enabled     = var.export_policy_enabled
  # zone_redundancy_enabled   = var.zone_redundancy_enabled

  # dynamic "georeplications" {
  #   for_each = var.georeplications
  #   content {
  #     location                = georeplications.value.location
  #     zone_redundancy_enabled = georeplications.value.zone_redundancy_enabled
  #     tags                    = georeplications.value.tags
  #   }
  # }

  tags = var.tags
}
