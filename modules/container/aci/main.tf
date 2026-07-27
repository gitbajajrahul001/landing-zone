resource "azurerm_container_group" "aci" {
  name                = var.container_group_name
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = var.os_type
  restart_policy      = var.restart_policy
  # ip_address_type     = var.ip_address_type
  # dns_name_label      = var.dns_name_label

  # Only created if private registry login details are provided
  dynamic "image_registry_credential" {
    for_each = var.image_registry_login_server != null ? [1] : []
    content {
      server   = var.image_registry_login_server
      username = var.image_registry_username
      password = var.image_registry_password
    }
  }

  container {
    name   = var.container_name
    image  = var.container_image
    cpu    = var.cpu_cores
    memory = var.memory_in_gb

    ports {
      port     = var.port
      protocol = var.protocol
    }
  }

  tags = var.tags
}