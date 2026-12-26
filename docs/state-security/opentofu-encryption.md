
## ADR: Client-Side State & Plan Encryption with OpenTofu

- **Status:** Accepted & Enforced
- **Context:** Infrastructure state files and saved `tfplan` artifacts can contain sensitive attributes (outputs, tokens, or resource metadata). Relying solely on GitLab's server-side storage encryption means data is encrypted at rest by the platform, not by the operator.
- **Decision:** Use OpenTofu's built-in `encryption {}` block (`pbkdf2` + `aes_gcm`) with `enforced = true` for both `state {}` and `plan {}`, backed by a masked, protected CI/CD variable (`TF_VAR_state_encryption_passphrase`).
- **Migration Path:** Enabled temporarily with `enforced = false` and an `unencrypted` fallback method for one `plan` → `apply` cycle to migrate the existing remote state to AES-GCM ciphertext, then removed the fallback and restored `enforced = true`.
- **Trade-offs:** Losing `TF_VAR_state_encryption_passphrase` makes the state and `tfplan` artifacts permanently unrecoverable, so the passphrase must be stored securely outside GitLab as a break-glass backup.
