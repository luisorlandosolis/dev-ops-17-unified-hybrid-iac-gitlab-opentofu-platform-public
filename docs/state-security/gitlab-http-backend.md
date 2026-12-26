# GitLab Managed HTTP Remote State Backend

`environments/proxmox-prod` stores OpenTofu state in GitLab's Managed HTTP Remote State backend with state locking enabled.

## Configuration Pattern

The `backend "http" {}` block stays empty in version control (`environments/proxmox-prod/backend.tf`) so project IDs, URLs, and credentials are never committed to Git. Connection details are injected at `tofu init` time via CI/CD variables and CLI flags:

- `TF_HTTP_ADDRESS` / `TF_HTTP_LOCK_ADDRESS` / `TF_HTTP_UNLOCK_ADDRESS`: GitLab project Terraform state API endpoints.
- `TF_HTTP_LOCK_METHOD`: `POST` | `TF_HTTP_UNLOCK_METHOD`: `DELETE`.
- `TF_HTTP_USERNAME` / `TF_HTTP_PASSWORD`: Injected from masked CI/CD variables (e.g., `GITLAB_STATE_TOKEN` with `api` scope, or short-lived `CI_JOB_TOKEN` where supported).
- `TF_HTTP_RETRY_WAIT_MIN`: `5` seconds for transient API/lock retries.

## Security Posture

- **Transport & At-Rest:** HTTPS in transit and GitLab server-side encryption at rest.
- **Client-Side Encryption:** Layered with OpenTofu native `pbkdf2` + `aes_gcm` encryption (`enforced = true`) for both `state` and `plan` artifacts—see [`opentofu-encryption.md`](opentofu-encryption.md).
- **Concurrency Control:** HTTP locking prevents concurrent `proxmox-apply` runs from corrupting state.
