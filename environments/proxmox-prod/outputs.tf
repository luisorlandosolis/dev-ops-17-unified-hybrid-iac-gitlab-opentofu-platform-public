output "proxmox_version" {
  description = "Proxmox VE version reported by the API"
  value       = data.proxmox_version.current.release
}

output "existing_vm_count" {
  description = "Number of VMs currently visible on <PROXMOX_NODE_B>"
  value       = length(data.proxmox_virtual_environment_vms.all.vms)
}
