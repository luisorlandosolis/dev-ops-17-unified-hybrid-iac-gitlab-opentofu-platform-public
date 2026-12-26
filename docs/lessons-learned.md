# Lessons Learned
- Keep `backend "http" {}` empty so GitLab CI/CD injects `TF_HTTP_*` values dynamically.
- Encrypting both `state` and `plan` protects cached `plan.cache` artifacts at rest—back up `TF_VAR_state_encryption_passphrase` safely.
- `azurerm ~> 4.0` strictly requires `ARM_SUBSCRIPTION_ID`.

## Proxmox API Token & Bash History Expansion (2026-12-24)
- **Symptom:** `curl` with double quotes around `"Authorization: PVEAPIToken=root@pam!gitlab-tofu=..."` failed with `HTTP/1.1 401 Authentication failed!`.
- **Cause:** Bash history expansion interpreted `!gitlab-tofu` inside double quotes, mutating the token ID.
- **Fix:** Always wrap the `Authorization` header in **single quotes** (`'Authorization: PVEAPIToken=...'`) when testing from Bash.

## Proxmox GitOps Runner & CI/CD Fixes (2026-12-24)
- **Git push target mismatch:** Local `main` was tracking `github-private/main`, so commits pushed to GitHub without triggering GitLab CI. Fix: run `git push origin main` (or reset default with `git push -u origin main`).
- **`tofu: command not found` (exit 127):** Because `jumpbox-proxmox-runner` uses the `shell` executor instead of Docker, jobs run directly on the jumpbox OS. Fix: installed OpenTofu `v1.13.13` natively via `install-opentofu.sh --install-method deb`.
- **Proxmox API credential error:** `PROXMOX_VE_API_TOKEN` only contained the UUID secret without the required prefix. Fix: updated to full `USER@REALM!TOKENID=<UUID>` format (`root@pam!gitlab-tofu=<UUID>`).
- **Non-blocking warnings noted:** `data "proxmox_virtual_environment_version"` deprecation (replace with `proxmox_version` before `bpg/proxmox` v1.0), `main-tofu-protected` cache path mismatch in subdirectory, and pending `jumpbox` kernel update (`6.8.0-137-generic` -> `6.8.0-155-generic`).

## GitLab HTTP Remote State Authentication (2026-12-26)
- **Symptom:** `Error refreshing state: HTTP remote state endpoint requires auth (HTTP/2 401, ratelimit-name: throttle_unauthenticated_api)`.
- **Root Causes & Fixes:**
  1. **Variable exposure:** `GITLAB_STATE_TOKEN` had *Protect variable* enabled, preventing GitLab from exporting it to unprotected branches. Unchecking it allowed the runner to receive `${GITLAB_STATE_TOKEN}`.
  2. **Token validity:** Earlier tokens returned `401` on `/api/v4/user` (or dropped values on paste). A clean Legacy PAT (`api` scope) returned `HTTP/2 200` on `/api/v4/user` and `HTTP/2 204` on the state endpoint.
- **Minor Warning Noted:** `WARNING: .terraform/: no matching files` during runner cache upload (cache path is repo-root relative instead of `environments/proxmox-prod/.terraform/`). Non-blocking.

## Phase 2 LXC Provisioning, CI Cache & Screenshot Sanitization (2026-12-26)
- **Runner Cache Path:** Changing `.gitlab-ci.yml` cache path to `environments/proxmox-prod/.terraform/` resolved the `no matching files` warning and eliminated provider re-downloads.
- **Template Version Update:** `debian-12-standard_12.7-1` was no longer available via `pveam`; replaced with `debian-12-standard_12.12-1_amd64.tar.zst`.
- **Non-blocking Systemd Warning:** `WARN: Systemd 252 detected. You may need to enable nesting.` If keeping `test-lxc-gitops` long-term, add `features { nesting = true }` to the container block.
- **Portfolio Screenshot Sanitization Checklist:** Before sharing pipeline screenshots publicly, blur:
  1. Group/namespace name (`Solis-group`) in breadcrumbs and browser tab title.
  2. Full name (`Luis Solis`) next to pipeline creator metadata.
  3. Job log username line (`export TF_HTTP_USERNAME=...`).
  4. Truncated token/correlation snippets (`token=eyJraWQiO...`, `correlation_id`).
  5. Runner ID in the right sidebar (`#62388554 (y7bi70Fk)`).
