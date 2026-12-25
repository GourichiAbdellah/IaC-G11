# À compléter : les sorties du module, utilisées par l'environnement
# pour appeler le module vm.
#
# - resource_group_name
# - location
# - subnet_id
output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "location" {
  value = azurerm_resource_group.rg.location
}

output "subnet_id" {
  value      = azurerm_subnet.subnet.id
  depends_on = [azurerm_subnet_network_security_group_association.nsg_subnet]
}
output "nsg_name" {
  value = azurerm_network_security_group.nsg.name
}
