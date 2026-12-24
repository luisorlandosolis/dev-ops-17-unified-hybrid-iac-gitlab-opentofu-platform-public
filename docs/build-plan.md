# Build Plan
- **Phase 1:** Azure prod starter (`environments/azure-prod`) + GitLab CI/CD + encrypted HTTP state.
- **Phase 2:** Scheduled drift detection (`tofu plan -detailed-exitcode`).
- **Phase 3:** Proxmox provider (`environments/proxmox-prod` — Dev-Ops-16 Aegis Nodes).
- **Phase 4:** Migrate `ARM_CLIENT_SECRET` to GitLab OIDC / Azure Workload Identity Federation.
