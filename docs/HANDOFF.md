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
