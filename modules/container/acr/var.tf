variable "resource_group_name" {
  type        = string
  description = "Resource group for the Container Registry."
}

variable "location" {
  type        = string
  description = "Azure region for the Container Registry."
}

variable "acr_name" {
  type        = string
  description = "Globally unique name for the Container Registry (5-50 alphanumeric characters, no hyphens -- ACR names cannot contain '-' or '_')."

  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.acr_name))
    error_message = "acr_name must be 5-50 characters, alphanumeric only (no hyphens, underscores, or other symbols)."
  }
}

variable "sku" {
  type        = string
  description = "Pricing tier. Basic/Standard = shared infra, no geo-replication, no network rules. Premium unlocks geo-replication, network_rule_set, quarantine/retention/trust policies, zone redundancy, and private endpoints."
  default     = "Basic"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "sku must be one of: Basic, Standard, Premium."
  }
}

variable "admin_enabled" {
  type        = bool
  description = "Enable the admin account (single shared username/password for registry-wide pull/push). Keep false and use AAD/managed identity + RBAC for anything beyond local dev."
  default     = false
}

variable "public_network_access_enabled" {
  type        = bool
  description = "Whether public network access is allowed. Set to false only if you're using private endpoints (Premium only) -- on Basic/Standard this is your only access path."
  default     = true
}

variable "anonymous_pull_enabled" {
  type        = bool
  description = "Allow anonymous, unauthenticated pull access to the registry. Almost never what you want outside of public sample-image scenarios."
  default     = false
}

variable "network_rule_bypass_option" {
  type        = string
  description = "Whether trusted Azure services can bypass network rules on this registry. Possible values: AzureServices, None."
  default     = "AzureServices"

  validation {
    condition     = contains(["AzureServices", "None"], var.network_rule_bypass_option)
    error_message = "network_rule_bypass_option must be 'AzureServices' or 'None'."
  }
}

variable "data_endpoint_enabled" {
  type        = bool
  description = "Enable dedicated data endpoints for this registry (per-region pull endpoints, mainly relevant for firewalled/locked-down network paths). Premium only."
  default     = false
}

# ---------------------------------------------------------------------------
# Premium-tier-only policies. Defaults below match Azure's own defaults for
# a Basic/Standard registry -- passing a non-default value on a lower SKU
# will fail Azure's API validation at apply, so we catch it at plan instead.
# ---------------------------------------------------------------------------

variable "quarantine_policy_enabled" {
  type        = bool
  description = "(Premium only) Quarantine newly pushed images pending a scan/trust decision before they're pullable."
  default     = false

  validation {
    condition     = !var.quarantine_policy_enabled || var.sku == "Premium"
    error_message = "quarantine_policy_enabled = true requires sku = \"Premium\"."
  }
}

variable "trust_policy_enabled" {
  type        = bool
  description = "(Premium only) Enable content trust (image signing). Microsoft has deprecated Docker Content Trust in favor of Notary Project tooling -- don't newly adopt this for signing workflows."
  default     = false

  validation {
    condition     = !var.trust_policy_enabled || var.sku == "Premium"
    error_message = "trust_policy_enabled = true requires sku = \"Premium\"."
  }
}

variable "retention_policy_in_days" {
  type        = number
  description = "(Premium only) Days to retain untagged manifests before automatic purge. Default 7 matches Azure's default and is a no-op on non-Premium SKUs."
  default     = 7
}

variable "export_policy_enabled" {
  type        = bool
  description = "(Premium only, requires public_network_access_enabled = false to disable) Whether image export out of the registry is allowed. Defaults to Azure's default (true/enabled)."
  default     = true

  validation {
    condition     = var.export_policy_enabled || var.sku == "Premium"
    error_message = "export_policy_enabled = false requires sku = \"Premium\"."
  }
}

variable "zone_redundancy_enabled" {
  type        = bool
  description = "(Premium only) Spread registry data across availability zones in the region. Changing this forces a new registry (immutable at creation)."
  default     = false

  validation {
    condition     = !var.zone_redundancy_enabled || var.sku == "Premium"
    error_message = "zone_redundancy_enabled = true requires sku = \"Premium\"."
  }
}

variable "georeplications" {
  type = list(object({
    location                 = string
    zone_redundancy_enabled  = optional(bool, false)
    tags                     = optional(map(string), {})
  }))
  description = "(Premium only) List of additional regions to replicate this registry into. Leave empty for Basic/Standard."
  default     = []
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to the Container Registry."
  default     = {}
}
