# Architecture Overview

## Control Flow
Engineer (MR) -> GitLab CI/CD (`validate` -> `plan` -> manual `apply`) -> GitLab Managed HTTP State (AES-GCM encrypted) -> Azure (`Dev-Ops-15.5 FinOps`) / Proxmox (`Dev-Ops-16 Aegis`).

## State & Security
- Remote backend: empty `backend "http" {}` wired via GitLab CI/CD `TF_HTTP_*` variables.
- Client-side encryption: OpenTofu native `pbkdf2` + `aes_gcm` for both `state` and `plan`.
