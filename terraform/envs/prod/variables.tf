variable "groupe" {
  description = "Identifiant du groupe, par exemple g1"
  type        = string
}

variable "location" {
  description = "Région Azure"
  type        = string
  default     = "francecentral"
}

variable "vm_size" {
  description = "Taille de la machine virtuelle"
  type        = string
  default     = "Standard_B1s"

  validation {
    condition = contains(
      ["Standard_B1s", "Standard_B2s", "Standard_B2ts_v2", "Standard_B2ats_v2"], var.vm_size
    )
    error_message = "Taille non autorisée."
  }
}

variable "admin_username" {
  description = "Utilisateur administrateur de la VM"
  type        = string
  default     = "azureuser"
}

variable "allowed_ssh_ip" {
  description = "IP publique de la salle, seule autorisée en SSH"
  type        = string
}

locals {
  prefix = coalesce(var.prefix, "tp2-${var.groupe}")
}

variable "prefix" {
  type    = string
  default = null
}

variable "address_space" {
  type    = list(string)
  default = ["10.0.0.0/16"]
}

variable "ssh_public_key" {
  type = string
}
