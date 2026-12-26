# Build Log
- **Phase 1 Bootstrap:** Created repo skeleton, OpenTofu starter, `.gitlab-ci.yml`, `.gitignore`, `scripts/sync-public.sh`, and core docs.

## 2026-12-24 — Proxmox Node B & GitLab Runner Onboarding
- Registered and activated self-hosted GitLab Runner `jumpbox-proxmox-runner` on `orlando@jumpbox` (tagged `proxmox`).
- Verified jumpbox-to-Proxmox reachability on `https://<PRIVATE_IP>:8006/` (`<PROXMOX_NODE_B>`, Proxmox VE 9.3.1).
- Created Proxmox API token `root@pam!gitlab-tofu` (no expiration, privilege separation disabled).
- Added 2 GitLab CI/CD variables (total now 7): `PROXMOX_VE_ENDPOINT` (Visible) and `PROXMOX_VE_API_TOKEN` (Masked, Protected, Expand disabled).
- Verified `GET /api2/json/nodes` returns `HTTP/1.1 200 OK` for `node/<PROXMOX_NODE_B>`.

## 2026-12-24 (Session 2) — Proxmox GitOps Smoke Test Passed (Pipeline #3245913000)
- **Commit:** `20e9320f` (`feat(proxmox): add read-only OpenTofu smoke test and GitLab CI jobs`)
- **Runner:** `jumpbox-proxmox-runner` (ID `y7bi70Fk5`, tag `proxmox`, v19.7.0, `shell`/`bash` executor on `orlando@jumpbox`)
- **Tooling:** OpenTofu `v1.13.13` (installed natively via `packages.opentofu.org` `.deb`), `bpg/proxmox` `v0.127.0`, temporary `local` backend
- **Pipeline `#3245913000` Results:**
  - `proxmox-plan`: **Passed** (`proxmox_version = "9.3"`, `existing_vm_count = 3`, `tfplan` artifact uploaded)
  - Azure `plan`: **Passed** (`hashicorp/azurerm v4.81.0`, `1 to add: azurerm_resource_group.devops17`)

## 2026-12-26 — GitLab HTTP Remote State Backend & Auth Fix Verified
- **Backend:** Migrated `environments/proxmox-prod/` to GitLab HTTP Remote State (`.../terraform/state/proxmox-prod`) with state locking.
- **Auth Configuration:** `TF_HTTP_USERNAME="luiso.solis"`, `TF_HTTP_PASSWORD="${GITLAB_STATE_TOKEN}"` (Legacy PAT with `api` scope, stored as Masked CI/CD variable).
- **Verified Pipeline Outcome:** Both `proxmox-plan` (`init -reconfigure` → `validate` → `plan -out=tfplan`, artifact uploaded `201 Created`) and `proxmox-apply` (manual gate, `0 added, 0 changed, 0 destroyed`) succeeded, persisting `existing_vm_count = 3` and `proxmox_version = "9.3"` to remote state.

## 2026-12-26 (Phase 2) — Cache Fix, First Managed LXC (`VMID 250`) & Clean Pipeline Proof
- **Commit:** `e12e1bb` (`feat(proxmox-prod): add test Debian LXC container for Phase 2`)
- **CI Cache Fix:** Updated `.gitlab-ci.yml` cache path from `.terraform/` to `environments/proxmox-prod/.terraform/`. Verified cache hit (`Successfully extracted cache`, 13 files reused `bpg/proxmox v0.127.0`).
- **Proxmox Prep (`<PROXMOX_NODE_B>`):** Downloaded `debian-12-standard_12.12-1_amd64.tar.zst` (118M) to `local` storage (`/var/lib/vz/template/cache/`).
- **Resource Added (`environments/proxmox-prod/test-lxc.tf`):** Unprivileged Debian 12 LXC (`test-lxc-gitops`, `VMID 250`, 1 vCPU, 512MB RAM, 8GB on `local-lvm`, `vmbr0` DHCP).
- **GitOps Provisioning:**
  - `proxmox-plan`: `Plan: 1 to add, 0 to change, 0 to destroy.` (`+ test_lxc_id = 250`, artifact uploaded `201 Created`).
  - `proxmox-apply`: **Succeeded** in 7s (`Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`). Outputs: `existing_vm_count = 3`, `proxmox_version = "9.3"`, `test_lxc_id = 250`.
- **Clean No-Changes Verification (Pipeline `#3250216434` / Job `#19327550203`):**
  - Multi-stage pipeline view shows `init`, `validate`, and `proxmox-plan` green.
  - `proxmox-plan` confirmed `main-tofu-protected` cache hit, OpenTofu `v1.13.13`, `bpg/proxmox v0.127.0`, `No changes. Your infrastructure matches the configuration.`, and `Job succeeded`.
