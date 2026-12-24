# Architecture Decision Records (ADRs)

## ADR-001: OpenTofu + GitLab Managed HTTP Backend
- **Status:** Accepted
- **Decision:** Use OpenTofu (`>= 1.8.0`) with GitLab's Managed HTTP state backend instead of a separate cloud storage account.

## ADR-002: Native Client-Side State & Plan Encryption
- **Status:** Accepted
- **Decision:** Encrypt both `state` and `plan.cache` using `pbkdf2` + `aes_gcm` via `TF_VAR_state_encryption_passphrase`.

## ADR-003: Manual Production Apply Gate
- **Status:** Accepted
- **Decision:** Run `apply` only on `$CI_DEFAULT_BRANCH` with `when: manual`, consuming the exact `plan.cache` artifact from `plan`.
