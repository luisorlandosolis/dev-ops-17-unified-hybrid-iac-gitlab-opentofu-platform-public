# Handoff Guide

## Current State
- Phase 1 skeleton created for `environments/azure-prod` with `backend.tf`, `providers.tf`, `variables.tf`, `main.tf`, and `outputs.tf`.
- `.gitlab-ci.yml` validated (`YAML OK`).
- Public/private sanitization pipeline ready at `scripts/sync-public.sh` + `scripts/redact.rules`.

## Required GitLab CI/CD Variables (Masked & Protected)
- `ARM_CLIENT_ID`
- `ARM_CLIENT_SECRET`
- `ARM_SUBSCRIPTION_ID`
- `ARM_TENANT_ID`
- `TF_VAR_state_encryption_passphrase`

## Next Steps
1. Drop architecture diagram into `diagrams/opentofu-gitlab-architecture.png`.
2. Add GitLab CI/CD variables and push to GitLab.
3. Verify `validate` -> `plan` -> manual `apply` on the smoke-test Resource Group.

## Update — 2026-12-24 (Proxmox Node B Ready)
- **Runner:** `jumpbox-proxmox-runner` active on `orlando@jumpbox`, tagged `proxmox`.
- **Proxmox Target:** `<PROXMOX_NODE_B>` (`https://<PRIVATE_IP>:8006/`, PVE 9.3.1) online and API-verified.
- **GitLab CI/CD Variables:** 7 total (5 Azure + `PROXMOX_VE_ENDPOINT`, `PROXMOX_VE_API_TOKEN`).
- **Next Steps:**
  1. *(Security Hygiene)* Regenerate `root@pam!gitlab-tofu` secret in Proxmox and update `PROXMOX_VE_API_TOKEN` in GitLab.
  2. Verify OpenTofu is installed on `orlando@jumpbox` (`tofu version`).
  3. Wire `environments/proxmox-prod/providers.tf` and `main.tf` using `bpg/proxmox` (`~> 0.66`) and `node_name = "<PROXMOX_NODE_B>"`.
  4. Add `proxmox-plan` and `proxmox-apply` jobs (tagged `proxmox`) to `.gitlab-ci.yml` and push.

## Update — 2026-12-24 (Pipeline #3245913000 Passed)
- **Status:** `proxmox-plan` (Node B: `proxmox_version = "9.3"`, `existing_vm_count = 3`) and Azure `plan` both **Passed**.
- **Commit:** `20e9320f` | **OpenTofu:** `v1.13.13` | **Provider:** `bpg/proxmox v0.127.0`
- **Next Steps:**
  1. Click **Play** on `proxmox-apply` in pipeline `#3245913000` (safe read-only state test).
  2. Replace `data "proxmox_virtual_environment_version" "current"` with `data "proxmox_version" "current"` in `environments/proxmox-prod/main.tf`.
  3. Migrate `environments/proxmox-prod/backend.tf` from `local` to GitLab HTTP remote state.
  4. Provision first real test VM or LXC resource block in `environments/proxmox-prod/main.tf`.

## Update — 2026-12-26 (GitLab HTTP Remote State Live & Verified)
- **Architecture:** GitLab CI/CD → `jumpbox-proxmox-runner` (v19.7.0, shell executor) → OpenTofu `v1.13.13` / `bpg/proxmox v0.127.0` → Proxmox VE 9.3 (`<PROXMOX_NODE_B>`) + GitLab HTTP Remote State (`proxmox-prod`).
- **Baseline Verified:** `existing_vm_count = 3`, `proxmox_version = "9.3"`, `0 added, 0 changed, 0 destroyed`.
- **Immediate Security Action:** Rotate `GITLAB_STATE_TOKEN` (revoke current token, generate new Legacy PAT with `api` scope, update Masked CI/CD variable, optionally re-enable *Protect variable* once `main` is confirmed protected).
- **Day-2 Ops:** Verify state lock under **Operate → Terraform states** in GitLab. Use `curl -i -u "luiso.solis:${TOKEN}" "<state_url>"` for local auth checks (expect `200` or `204`).

## Update — 2026-12-26 (Phase 2 Complete — dev-ops-17 Verified End-to-End)
- **Status:** Complete (Phase 1 Foundation & Phase 2 First Managed Resource verified).
- **Latest Commit:** `e12e1bb`
- **Clean Verification Proof:** Pipeline `#3250216434` (`init`, `validate`, `proxmox-plan` green) / Job `#19327550203` (`No changes. Your infrastructure matches the configuration.`).
- **Live Managed Resource:** `test-lxc-gitops` (`VMID 250`, Debian 12 LXC, `local-lvm` 8GB, `vmbr0` DHCP).
- **Outputs:** `existing_vm_count = 3`, `proxmox_version = "9.3"`, `test_lxc_id = 250`.
- **Check Assigned IP (from `<PROXMOX_NODE_B>`):** `pct exec 250 -- ip -4 addr show eth0`
- **Destroy Test Container Later:** Remove `environments/proxmox-prod/test-lxc.tf`, push to `main`, review `proxmox-plan` (`1 to destroy`), and trigger `proxmox-apply`.
