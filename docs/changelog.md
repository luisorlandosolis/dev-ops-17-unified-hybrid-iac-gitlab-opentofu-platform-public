# Changelog
## Unreleased
- Initial Phase 1 scaffold for `dev-ops-17-opentofu-gitlab-iac`.

### 2026-12-24
- Verified Proxmox Node B (`<PROXMOX_NODE_B>`, PVE 9.3.1) connectivity and API token authentication (`root@pam!gitlab-tofu`).
- Registered `jumpbox-proxmox-runner` (tagged `proxmox`) and added `PROXMOX_VE_ENDPOINT` / `PROXMOX_VE_API_TOKEN` to GitLab CI/CD variables.
- Updated `scripts/redact.rules` to scrub Node B IP, hostname, and SSL fingerprint from public mirror syncs.

### 2026-12-24 (Smoke Test)
- Passed first end-to-end Proxmox GitOps smoke test (`proxmox-plan` in pipeline `#3245913000`, commit `20e9320f`).
- Installed OpenTofu `v1.13.13` natively on `jumpbox` and fixed `PROXMOX_VE_API_TOKEN` format in GitLab CI/CD variables.

### 2026-12-26 (Remote State & Ops Handoff)
- Migrated `environments/proxmox-prod/` to GitLab HTTP Remote State backend with locking.
- Resolved `401 Unauthorized` state backend auth (`GITLAB_STATE_TOKEN` branch protection + Legacy PAT `api` scope).
- Verified non-destructive `proxmox-plan` and `proxmox-apply` baseline (`0 added, 0 changed, 0 destroyed`) persisted to remote state.

### 2026-12-26 (Phase 2 — Complete)
- Fixed `.gitlab-ci.yml` OpenTofu cache path to `environments/proxmox-prod/.terraform/`.
- Added `environments/proxmox-prod/test-lxc.tf` and provisioned first managed LXC container (`VMID 250`, `test-lxc-gitops`) via GitLab CI + OpenTofu (`1 added, 0 changed, 0 destroyed`).
- Captured clean no-changes verification proof in Pipeline `#3250216434` (`proxmox-plan` job `#19327550203`).
