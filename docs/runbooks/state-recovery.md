# State Recovery & Break-Glass Runbook

Because `environments/proxmox-prod` enforces client-side AES-GCM encryption (`enforced = true`), recovery depends on having both the GitLab remote state and the encryption passphrase.

## Critical Warning
- **Losing `TF_VAR_state_encryption_passphrase` makes the remote state and saved `tfplan` artifacts permanently unrecoverable.** Store a break-glass copy securely outside GitLab (e.g., in a password manager).

## Common Recovery Scenarios
1. **Stale State Lock:** Confirm no active job is running, then unlock via **Operate -> Terraform states -> Unlock** or `tofu force-unlock <LOCK_ID>`.
2. **Corrupted State:** Download or roll back to the last known-good encrypted version in **Operate -> Terraform states**, then verify with `proxmox-plan`.
3. **Passphrase Rotation:** Temporarily add a `fallback` block with the old key, run one `plan -> apply` cycle, remove the fallback, restore `enforced = true`, and update `TF_VAR_state_encryption_passphrase`.
4. **Lost Passphrase:** Back up the unrecoverable state for audit history, reset the state slot, and re-import live resources into a fresh encrypted state using `tofu import`.
