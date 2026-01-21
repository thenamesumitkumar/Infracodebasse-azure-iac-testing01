# Location and naming
variable "location" {
  description = "Azure region where resources will be deployed"
  type        = string
  default     = "East US"
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "rg-vm-production"
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "prod"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "azurevm"
}

# Networking
variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_address_prefix" {
  description = "Address prefix for the main subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "bastion_subnet_address_prefix" {
  description = "Address prefix for the Azure Bastion subnet (must be named AzureBastionSubnet)"
  type        = string
  default     = "10.0.2.0/24"
}

# Virtual Machine
variable "vm_size" {
  description = "Size of the virtual machine"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "admin_username" {
  description = "Admin username for the virtual machine"
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Admin password for the virtual machine (leave empty to use SSH key authentication)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "ssh_public_key_path" {
  description = "Path to SSH public key file for Linux VMs"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "vm_os_type" {
  description = "Operating system type (Linux or Windows)"
  type        = string
  default     = "Linux"
  validation {
    condition     = contains(["Linux", "Windows"], var.vm_os_type)
    error_message = "VM OS type must be either 'Linux' or 'Windows'."
  }
}

# Storage
variable "os_disk_size_gb" {
  description = "Size of the OS disk in GB"
  type        = number
  default     = 128
}

variable "data_disk_count" {
  description = "Number of data disks to attach"
  type        = number
  default     = 2
}

variable "data_disk_size_gb" {
  description = "Size of each data disk in GB"
  type        = number
  default     = 256
}

variable "disk_storage_account_type" {
  description = "Storage account type for disks"
  type        = string
  default     = "Premium_LRS"
}

# Tags
variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Environment = "Production"
    Project     = "Azure VM Deployment"
    ManagedBy   = "Terraform"
  }
}