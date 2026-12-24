terraform {
  required_version = ">= 1.7.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  # OpenTofu client-side state encryption (AES-GCM)
  encryption {
    key_provider "pbkdf2" "state_key" {
      passphrase = var.state_encryption_passphrase
    }

    method "aes_gcm" "state_aes" {
      keys = key_provider.pbkdf2.state_key
    }

    state {
      method = method.aes_gcm.state_aes
    }

    plan {
      method = method.aes_gcm.state_aes
    }
  }
}

variable "state_encryption_passphrase" {
  type        = string
  sensitive   = true
  description = "Passphrase for OpenTofu client-side state encryption"
}

provider "azurerm" {
  features {}
}
