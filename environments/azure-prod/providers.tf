terraform {
  required_version = ">= 1.8.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  encryption {
    key_provider "pbkdf2" "gitlab_state_key" {
      passphrase = var.state_encryption_passphrase
    }

    method "aes_gcm" "encrypted_state" {
      keys = key_provider.pbkdf2.gitlab_state_key
    }

    state {
      method = method.aes_gcm.encrypted_state
    }

    plan {
      method = method.aes_gcm.encrypted_state
    }
  }
}

variable "state_encryption_passphrase" {
  type        = string
  sensitive   = true
  description = "Passphrase for OpenTofu client-side state encryption (injected via CI/CD)"
}

provider "azurerm" {
  features {}
}
