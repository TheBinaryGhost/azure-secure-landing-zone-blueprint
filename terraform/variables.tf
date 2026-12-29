# Reference Starter Terraform — non-sensitive example variables only.
# Never commit real subscription IDs, tenant IDs, passwords, or SSH private keys.

variable "project_prefix" {
  description = "Short lowercase prefix used in resource names (e.g., org-prod)."
  type        = string
  default     = "org-lz"
}

variable "location" {
  description = "Azure region for deployment."
  type        = string
  default     = "eastus"
}

variable "vnet_address_space" {
  description = "CIDR block for the landing zone VNet."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_prefixes" {
  description = "CIDR prefixes matching the documented 4-subnet topology."
  type = object({
    web     = string
    app     = string
    db      = string
    bastion = string
  })
  default = {
    web     = "10.0.1.0/24"
    app     = "10.0.2.0/24"
    db      = "10.0.3.0/24"
    bastion = "10.0.4.0/24"
  }
}

variable "admin_username" {
  description = "SSH administrator username for Linux VMs."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH RSA/ED25519 PUBLIC key (never supply a private key!)."
  type        = string
}

variable "tags" {
  description = "Governance and cost-allocation tags applied to all resources."
  type        = map(string)
  default = {
    environment         = "reference"
    managed_by          = "terraform"
    data_classification = "internal"
  }
}
