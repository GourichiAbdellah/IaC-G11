# Module vm : IP publique, carte réseau et machine virtuelle.
#
# À compléter : déplacer ici les trois ressources de la séance 2,
# en gardant les mêmes noms de ressources (pip, nic, vm).
# Le module reçoit le contenu de la clé publique (ssh_public_key), pas son chemin :
# il ne lit aucun fichier du poste qui l'appelle.
resource "azurerm_public_ip" "pip" {
  name                = "pip-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_network_interface" "nic" {
  # checkov:skip=CKV_AZURE_119:IP publique requise pour Ansible et le tunnel SSH du TP, acces SSH filtre par le NSG.
  name                = "nic-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip.id
  }
}

resource "azurerm_linux_virtual_machine" "vm" {
  allow_extension_operations      = false
  name                            = "vm-${var.prefix}"
  location                        = var.location
  resource_group_name             = var.resource_group_name
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.nic.id]
  tags                            = var.tags

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}