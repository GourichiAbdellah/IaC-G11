groupe         = "g11"
allowed_ssh_ip = "196.200.133.179/32" # à remplacer par l'IP de la salle : curl -s https://ifconfig.me
location       = "austriaeast"
vm_size        = "Standard_B2ats_v2"
prefix         = "tp4-g11-prod"
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILeawcaEaNkaXxriB+QCo/YuDEPdywMii1oE5e1zzF7T pipeline-g11"
address_space  = ["10.2.0.0/16"]
