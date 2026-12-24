# Lessons Learned
- Keep `backend "http" {}` empty so GitLab CI/CD injects `TF_HTTP_*` values dynamically.
- Encrypting both `state` and `plan` protects cached `plan.cache` artifacts at rest—back up `TF_VAR_state_encryption_passphrase` safely.
- `azurerm ~> 4.0` strictly requires `ARM_SUBSCRIPTION_ID`.
