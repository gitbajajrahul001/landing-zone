variable "linux_admin_password" {
  description = "Linux VM administrator password."
  type        = string
  sensitive   = true
}

variable "windows_admin_password" {
  description = "Windows VM administrator password."
  type        = string
  sensitive   = true
}

variable "key_vault_secret_value" {
  description = "Value of the sample Key Vault secret."
  type        = string
  sensitive   = true
}

variable "spn_object_id" {
  description = "Object ID of the service principal."
  type        = string
}

variable "tenant_id" {
  description = "Azure tenant ID."
  type        = string
}

variable "subscription_id" {
  description = "Azure subscription ID."
  type        = string
}

variable "client_id" {
  description = "Azure service principal client ID."
  type        = string
}

variable "client_secret" {
  description = "Azure service principal client secret."
  type        = string
  sensitive   = true
}