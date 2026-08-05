######### ACI ##########

module "aci" {
  source = "../../modules/container/aci"

  resource_group_name  = azurerm_resource_group.rg-payg-001.name
  location             = azurerm_resource_group.rg-payg-001.location
  container_group_name = "${local.aci_prefix}-${local.standard_suffix}"

  os_type        = "Linux"
  restart_policy = "Never"

  # Container Configuration
  container_name  = "${local.aci_prefix}-${local.standard_suffix}"
  container_image = "acrpayg001.azurecr.io/coa:v1.0.0"
  cpu_cores       = 0.5
  memory_in_gb    = 1.5

  # # Public Access / Networking Configuration
  # ip_address_type = "Public"
  # dns_name_label  = "myapp-${local.standard_suffix}"
  # port            = 80
  # protocol        = "TCP"

  #Optional: If pulling images directly from your child ACR module
  image_registry_login_server = module.acr.login_server
  image_registry_username     = module.acr.admin_username
  image_registry_password     = module.acr.admin_password

  tags = {
    cost-center = "payg"
    owner       = "bajajrahul001@gmail.com"
  }
}