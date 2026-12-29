output "resource_group_name" {
  description = "Landing zone resource group name."
  value       = azurerm_resource_group.main.name
}

output "vnet_id" {
  description = "Landing zone virtual network resource ID."
  value       = azurerm_virtual_network.main.id
}

output "web_public_ip" {
  description = "Public IP assigned to the web tier (replace with WAF/App Gateway in production)."
  value       = azurerm_public_ip.web.ip_address
}

output "nat_gateway_public_ip" {
  description = "Static egress IP used by the app and database subnets."
  value       = azurerm_public_ip.nat.ip_address
}

output "app_internal_lb_private_ip" {
  description = "Private frontend IP of the internal app load balancer."
  value       = azurerm_lb.app_internal.frontend_ip_configuration[0].private_ip_address
}

output "storage_account_name" {
  description = "CIS-hardened Storage Account name."
  value       = azurerm_storage_account.assets.name
}
