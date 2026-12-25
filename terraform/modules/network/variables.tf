# À compléter : les entrées du module.
#
# | Entrée         | Type         |
# | -------------- | ------------ |
# | prefix         | string       |
# | location       | string       |
# | address_space  | list(string) |
# | allowed_ssh_ip | string       |
# | tags           | map(string)  |
variable "prefix" {
  type = string
}

variable "location" {
  type = string
}

variable "address_space" {
  type = list(string)
}

variable "allowed_ssh_ip" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = null
}