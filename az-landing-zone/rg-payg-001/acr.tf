# -----------------------------------------------------------------------------
# Azure Container Registry
# Stores container images for workloads deployed into this landing zone.
# -----------------------------------------------------------------------------

# add to locals.tf:
#   acr_prefix = "acr"

module "acr" {
  source = "../../modules/container/acr"

  resource_group_name = azurerm_resource_group.rg-payg-001.name
  location            = azurerm_resource_group.rg-payg-001.location

  # ACR names can't contain hyphens -- can't reuse local.standard_suffix as-is,
  # matches your existing non-standard_suffix pattern used for storage_account.
  acr_name = "${local.acr_prefix}${local.non-standard_suffix}"

  sku           = "Basic"
  admin_enabled = true

  tags = {
    cost-center = "payg"
    owner       = "bajajrahul001@gmail.com"
  }
}
