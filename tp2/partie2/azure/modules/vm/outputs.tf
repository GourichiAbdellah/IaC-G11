# À compléter : la sortie du module.
#
# - public_ip
output "public_ip" {
  value = azurerm_public_ip.pip.ip_address
}