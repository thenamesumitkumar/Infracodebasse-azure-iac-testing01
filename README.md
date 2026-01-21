# Azure VM Production Infrastructure

This Terraform configuration deploys a production-ready Azure Virtual Machine infrastructure based on Azure best practices with comprehensive security, monitoring, and networking components.

## Architecture Overview

This deployment creates:

- **Resource Group** - Logical container for all resources
- **Virtual Network** with two subnets:
  - Main subnet for the VM with NAT Gateway for outbound internet access
  - Dedicated Azure Bastion subnet for secure remote access
- **Virtual Machine** (Linux or Windows) with managed identity
- **Azure Bastion** for secure RDP/SSH access without exposing VM to internet
- **NAT Gateway** for secure outbound internet connectivity
- **Network Security Groups** with production-ready security rules
- **Storage Account** for diagnostics and logs
- **Managed Disks** (OS disk + configurable data disks)
- **Monitoring Stack**:
  - Log Analytics Workspace
  - Application Insights
  - Azure Monitor agents
  - Metric alerts for CPU and memory
- **Data Collection Rules** for comprehensive VM monitoring

## Prerequisites

1. **Azure CLI** installed and authenticated
2. **Terraform** >= 1.0 installed
3. **SSH key pair** (for Linux VMs) - generate with: `ssh-keygen -t rsa -b 2048`
4. **Azure subscription** with sufficient permissions

## Quick Start

### 1. Set Azure Authentication

Ensure you're logged into Azure CLI:

```bash
az login
az account set --subscription "your-subscription-id"
```

### 2. Configure Variables

Create a `terraform.tfvars` file (see example below) or modify the defaults in `variables.tf`.

### 3. Deploy Infrastructure

```bash
# Initialize Terraform
terraform init

# Review the deployment plan
terraform plan

# Deploy the infrastructure
terraform apply
```

### 4. Access Your VM

After deployment, use Azure Bastion to connect:

1. Go to [Azure Portal](https://portal.azure.com)
2. Navigate to your Virtual Machine
3. Click "Bastion" in the left menu
4. Connect using your credentials

## Configuration Examples

### terraform.tfvars Example

```hcl
# Basic Configuration
location            = "East US"
resource_group_name = "rg-myapp-prod"
environment        = "prod"
project_name       = "myapp"

# VM Configuration
vm_os_type         = "Linux"  # or "Windows"
vm_size           = "Standard_D2s_v3"
admin_username    = "azureuser"
ssh_public_key_path = "~/.ssh/id_rsa.pub"  # for Linux VMs

# For Windows VMs, set a strong password:
# admin_password = "YourSecurePassword123!"

# Networking
vnet_address_space             = ["10.1.0.0/16"]
subnet_address_prefix          = "10.1.1.0/24"
bastion_subnet_address_prefix  = "10.1.2.0/24"

# Storage
data_disk_count    = 2
data_disk_size_gb  = 512
disk_storage_account_type = "Premium_LRS"

# Tags
tags = {
  Environment   = "Production"
  Project      = "MyApp"
  Owner        = "Platform Team"
  CostCenter   = "IT"
}
```

### Linux VM Example

```hcl
vm_os_type          = "Linux"
admin_username      = "azureuser"
ssh_public_key_path = "~/.ssh/id_rsa.pub"
admin_password      = ""  # Leave empty for SSH key auth
```

### Windows VM Example

```hcl
vm_os_type     = "Windows"
admin_username = "azureadmin"
admin_password = "SecurePassword123!"
```

## Security Features

- **No direct internet access** - VM only accessible via Azure Bastion
- **NAT Gateway** provides secure outbound internet connectivity
- **Network Security Groups** with restrictive rules
- **System-assigned managed identity** for Azure services access
- **Boot diagnostics** enabled for troubleshooting
- **Encrypted managed disks** (configurable)
- **Azure Monitor agents** for security monitoring

## Monitoring and Alerting

The configuration includes comprehensive monitoring:

- **Azure Monitor Agent** installed on VM
- **Dependency Agent** for application insights
- **Log Analytics Workspace** for centralized logging
- **Application Insights** for application performance monitoring
- **Metric Alerts** for:
  - High CPU utilization (>80%)
  - Low available memory (<1GB)

## Outputs

After deployment, Terraform outputs important information:

- VM connection instructions
- Resource names and IDs
- IP addresses
- Monitoring workspace details

View outputs:

```bash
terraform output
```

## Cost Optimization

To reduce costs in non-production environments:

- Use smaller VM sizes (e.g., `Standard_B2s`)
- Use Standard_LRS storage instead of Premium_LRS
- Reduce data disk sizes
- Disable Azure Bastion Standard features

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will permanently delete all resources and data.

## Customization

### Network Security Groups

Modify `security.tf` to adjust security rules based on your requirements. The default configuration is restrictive for security.

### VM Extensions

Additional VM extensions can be added in `compute.tf` for:

- Antimalware protection
- Backup agents
- Custom monitoring solutions
- Domain join (for Windows VMs)

### Storage

The storage account network rules are configured to deny public access. Adjust `storage.tf` to add your management IP addresses to the `ip_rules` list.

## Troubleshooting

### Common Issues

1. **SSH Key Not Found**: Ensure the SSH public key path is correct in your tfvars
2. **Storage Account Name Conflict**: Storage names must be globally unique
3. **VM Size Not Available**: Some VM sizes aren't available in all regions
4. **Bastion Deployment Slow**: Azure Bastion can take 10-15 minutes to deploy

### Logs and Monitoring

- Check Azure Monitor for VM performance metrics
- Use Log Analytics for detailed system logs
- Boot diagnostics are available in the Azure Portal

## Support

This configuration follows Azure Well-Architected Framework principles for:

- **Reliability**: Managed disks, monitoring, alerting
- **Security**: Bastion access, NSGs, managed identity
- **Cost Optimization**: Configurable disk types and sizes
- **Operational Excellence**: Comprehensive monitoring and logging
- **Performance Efficiency**: Premium storage options, monitoring

For issues or questions, check the Terraform Azure provider documentation at [registry.terraform.io/providers/hashicorp/azurerm](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs).