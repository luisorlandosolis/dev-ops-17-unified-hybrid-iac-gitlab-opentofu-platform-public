terraform {
  required_version = ">= 1.6.0"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.66.0"
    }
  }
}

provider "proxmox" {
  # Reads PROXMOX_VE_ENDPOINT and PROXMOX_VE_API_TOKEN automatically from GitLab CI/CD
  insecure = true
}

variable "state_encryption_passphrase" {
  type        = string
  description = "Passphrase for OpenTofu client-side state and plan encryption"
  sensitive   = true
}

terraform {
  encryption {
    key_provider "pbkdf2" "default" {
      passphrase = var.state_encryption_passphrase
    }

    method "aes_gcm" "default" {
      keys = key_provider.pbkdf2.default
    }


    state {
      method   = method.aes_gcm.default
      enforced = true

    }

    plan {
      method   = method.aes_gcm.default
      enforced = true
    }
  }
}
