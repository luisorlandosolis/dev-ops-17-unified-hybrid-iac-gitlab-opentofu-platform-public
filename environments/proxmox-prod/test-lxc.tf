resource "proxmox_virtual_environment_container" "test_lxc" {
  description = "Managed by OpenTofu via GitLab CI (Phase 2 test)"
  node_name   = "<PROXMOX_NODE_B>"
  vm_id       = 250

  unprivileged = true
  started      = true

  cpu {
    cores = 1
  }

  memory {
    dedicated = 512
  }

  disk {
    datastore_id = "local-lvm"
    size         = 8
  }

  network_interface {
    name   = "eth0"
    bridge = "vmbr0"
  }

  operating_system {
    template_file_id = "local:vztmpl/debian-12-standard_12.12-1_amd64.tar.zst"
    type             = "debian"
  }

  initialization {
    hostname = "test-lxc-gitops"

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }
}

output "test_lxc_id" {
  description = "VMID of the GitOps-managed test LXC container"
  value       = proxmox_virtual_environment_container.test_lxc.vm_id
}
