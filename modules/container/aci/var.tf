variable "container_group_name" {
  description = "Specifies the name of the Container Group."
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group in which to create the Container Group."
  type        = string
}

variable "location" {
  description = "Specifies the Azure location where the resource exists."
  type        = string
}

variable "os_type" {
  description = "The OS for the containers in the container group. Options: Linux, Windows."
  type        = string
  default     = "Linux"
}

variable "restart_policy" {
  description = "Restart policy for the container group. Options: Always, OnFailure, Never."
  type        = string
  default     = "Always"
}

# variable "ip_address_type" {
#   description = "Specifies the IP address type of the container group. Options: Public, Private, None."
#   type        = string
#   default     = "Public"
# }

# variable "dns_name_label" {
#   description = "The DNS label for the public IP. Must be globally unique."
#   type        = string
#   default     = null
# }

# Container Specifications
variable "container_name" {
  description = "The name of the individual container."
  type        = string
}

variable "container_image" {
  description = "The container image name and tag (e.g., mcr.microsoft.com/azuredocs/aci-helloworld:latest)."
  type        = string
}

variable "cpu_cores" {
  description = "The required number of CPU cores."
  type        = number
  default     = 0.5
}

variable "memory_in_gb" {
  description = "The required memory in GB."
  type        = number
  default     = 1.5
}

variable "port" {
  description = "The network port to open on the container."
  type        = number
  default     = 80
}

variable "protocol" {
  description = "The network protocol. Options: TCP, UDP."
  type        = string
  default     = "TCP"
}

# Optional Private Registry Credentials (e.g., for ACR integration)
variable "image_registry_login_server" {
  description = "The login server for private container registry."
  type        = string
  default     = null
}

variable "image_registry_username" {
  description = "The username for private container registry."
  type        = string
  default     = null
  sensitive   = true
}

variable "image_registry_password" {
  description = "The password for private container registry."
  type        = string
  default     = null
  sensitive   = true
}

variable "tags" {
  description = "A mapping of tags to assign to the resource."
  type        = map(string)
  default     = {}
}