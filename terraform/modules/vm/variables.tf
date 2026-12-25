# À compléter : les entrées du module.
#
# | Entrée              | Type        | Valeur par défaut |
# | ------------------- | ----------- | ----------------- |
# | prefix              | string      |                   |
# | location            | string      |                   |
# | resource_group_name | string      |                   |
# | subnet_id           | string      |                   |
# | vm_size             | string      | Standard_B1s      |
# | admin_username      | string      | azureuser         |
# | ssh_public_key      | string      |                   |
# | tags                | map(string) |                   |
variable "prefix" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "vm_size" {
  type = string
}

variable "admin_username" {
  type = string
}

variable "ssh_public_key" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = null
}