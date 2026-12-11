module "network" {
  source         = "../../modules/network"
  prefix         = local.prefix
  location       = var.location
  address_space  = var.address_space
  allowed_ssh_ip = var.allowed_ssh_ip
}

module "vm" {
  tags = { exercice_verrou = "tp2" }
  source              = "../../modules/vm"
  prefix              = local.prefix
  location            = module.network.location
  resource_group_name = module.network.resource_group_name
  subnet_id           = module.network.subnet_id
  vm_size             = var.vm_size
  admin_username      = var.admin_username
  ssh_public_key      = file(pathexpand("~/.ssh/id_rsa.pub"))
}

output "public_ip" {
  value = module.vm.public_ip
}