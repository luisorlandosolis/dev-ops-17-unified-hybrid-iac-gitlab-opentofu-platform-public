data "proxmox_version" "current" {}

data "proxmox_virtual_environment_vms" "all" {
  node_name = var.proxmox_node
}
