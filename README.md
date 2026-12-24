# Dev-Ops-17: OpenTofu & GitLab CI/CD Infrastructure-as-Code Platform
![Dev-Ops-17 OpenTofu & GitLab CI/CD Architecture](diagrams/opentofu-gitlab-architecture.png)


![OpenTofu](https://img.shields.io/badge/IaC-OpenTofu_>=1.8.0-FFDA18?style=flat&logo=opentofu&logoColor=black)
![GitLab CI/CD](https://img.shields.io/badge/CI%2FCD-GitLab_Pipelines-FC6D26?style=flat&logo=gitlab&logoColor=white)
![Azure](https://img.shields.io/badge/Cloud-Azure_FinOps_Stack-0078D4?style=flat&logo=microsoftazure&logoColor=white)
![Proxmox](https://img.shields.io/badge/Virtualization-Proxmox_Aegis_Nodes-E57000?style=flat&logo=proxmox&logoColor=white)
![Encryption](https://img.shields.io/badge/State_Security-AES--GCM_Encrypted-22C55E?style=flat)

---

## 1. Overview & Executive Summary

Modern multi-cloud and hybrid platform engineering requires declarative, auditable infrastructure changes with zero plaintext state leakage and automated drift visibility.
**Dev-Ops-17** establishes a unified Infrastructure-as-Code (IaC) control plane powered by **OpenTofu** and **GitLab CI/CD**. Engineers propose infrastructure changes strictly through a Merge Request (MR) workflow that drives an automated `Validate → Plan → Approve → Apply` lifecycle across **Azure** (`Dev-Ops-15.5 FinOps Stack`) and **Proxmox** (`Dev-Ops-16 Aegis Nodes`), backed by GitLab's Managed HTTP state backend with native client-side encryption.
**Security & Sanitization Design:** All public-facing configurations and documentation are production-ready and completely free of private RFC1918 IPs, internal hostnames, tenant/subscription IDs, and credentials. Environment-specific secrets and backend URLs are injected dynamically at runtime via GitLab CI/CD variables, enforced by an automated `rsync` + `sed` sanitization mirror pipeline (`scripts/sync-public.sh`).

### Architectural Design Principles

- **Zero-Plaintext State at Rest:** Every `state` and `plan` artifact is encrypted client-side using OpenTofu's native `pbkdf2` key provider and `aes_gcm` cipher before leaving the runner.
- **Dynamic Backend Injection:** `backend "http" {}` blocks remain empty in version control; GitLab injects `TF_HTTP_*` endpoints and short-lived `CI_JOB_TOKEN` credentials dynamically at `tofu init` time.
- **Gated Execution & Continuous Drift Detection:** Production applies require explicit manual approval after plan review, while scheduled pipelines continuously run `tofu plan -detailed-exitcode` to catch out-of-band configuration drift.

---

## 2. Architecture & Control Flow

### Baseline Platform Scope (Phase 1: Azure Prod Starter)

```text
ENGINEER (MR WORKFLOW)                GITLAB CI/CD RUNNER (OpenTofu 1.8)
+-----------------------------+      +-----------------------------------+
| Feature Branch / MR         | ---> | [validate] fmt -check + validate  |
|   environments/azure-prod/  |      | [plan]     tofu plan -out=plan    |
|   - backend.tf (empty http) |      | [apply]    manual approval gate   |
|   - providers.tf (aes_gcm)  |      +-----------------------------------+
+-----------------------------+                        |
                                                       v
                                     +-----------------------------------+
                                     | GitLab Managed HTTP State Backend |
                                     | (Client-Side AES-GCM Encrypted)   |
                                     +-----------------------------------+
```

### Target Multi-Provider Topology (Phases 1–3)

```text
[Engineer MR Workflow]
          |
          v
+-----------------------------------+       +-----------------------------------+
|   GitLab Repo & CI/CD Pipeline    | ----> |   GitLab Managed HTTP State       |
|   Validate -> Plan -> Approve     |       |   (Client-Side Encrypted)         |
|   -> Apply                        |       +-----------------------------------+
+-----------------------------------+
          |
          +-------------------------------> [Scheduled Drift Detection]
          |                                 (tofu plan -detailed-exitcode)
          +-------------------------------> [Azure Provider - FinOps 15.5]
          +-------------------------------> [Proxmox Provider - Aegis 16]
```

---

## 3. Technology Stack & Infrastructure Inventory

| Layer | Technologies & Standards | Live / Target Specification |
| :--- | :--- | :--- |
| **IaC Engine** | OpenTofu (>= 1.8.0), ghcr.io/opentofu/opentofu:1.8 | Executes declarative provisioning, formatting checks, validation, and encrypted plan caching. |
| **CI/CD & Orchestration** | GitLab CI/CD (.gitlab-ci.yml), MR Workflow | Runs validate -> plan -> manual apply stages with dynamic CI_JOB_TOKEN backend authentication. |
| **Remote State Backend** | GitLab Managed HTTP Backend (backend "http" {}) | Stores Terraform/OpenTofu state remotely with HTTP locking (POST / DELETE lock endpoints). |
| **State & Plan Security** | OpenTofu Native Encryption (pbkdf2 + aes_gcm) | Encrypts both state and plan.cache artifacts client-side via TF_VAR_state_encryption_passphrase. |
| **Cloud Provider (Phase 1)** | Azure (hashicorp/azurerm ~> 4.0) | Manages cloud resources for the **Dev-Ops-15.5 FinOps Stack** (environments/azure-prod). |
| **On-Prem Provider (Future)** | Proxmox Provider (environments/proxmox-prod) | Manages bare-metal/VM nodes for the **Dev-Ops-16 Aegis Nodes**. |
| **Drift Detection (Future)** | GitLab Scheduled Pipelines | Runs tofu plan -detailed-exitcode on a schedule to detect out-of-band infrastructure changes. |

---

## 4. Key Capabilities & Engineering Standards

1. **Client-Side State & Plan Encryption:** Native OpenTofu encryption blocks protect both state files and CI/CD plan.cache artifacts at rest using AES-GCM.
2. **Dynamic, Secretless Backend Wiring:** Leaving backend "http" {} empty avoids hardcoding project IDs, URLs, or tokens in Git.
3. **Human-in-the-Loop Production Applies:** The apply stage is strictly when: manual and consumes the exact artifact produced by plan.
4. **Automated Secret & Topology Sanitization:** Dual-repository sync (scripts/sync-public.sh + scripts/redact.rules) strips RFC1918 IPs, internal hostnames, and tenant/subscription IDs prior to public publication.

### GitLab CI/CD Variables Matrix (Private Only)

| Variable | Visibility / Protection | Purpose |
| :--- | :--- | :--- |
| ARM_CLIENT_ID | Masked / Protected | Azure Service Principal App ID |
| ARM_CLIENT_SECRET | Masked / Protected | Azure Service Principal Secret |
| ARM_SUBSCRIPTION_ID | Masked / Protected | Target Azure Subscription ID (required by azurerm ~> 4.0) |
| ARM_TENANT_ID | Masked / Protected | Azure AD / Entra Tenant ID |
| TF_VAR_state_encryption_passphrase | Masked / Protected | Passphrase for OpenTofu client-side state/plan encryption |

---

## Architecture & Operational Milestones

| Phase | Scope | Status |
| :--- | :--- | :--- |
| **Phase 1** | environments/azure-prod starter (backend.tf, providers.tf, minimal .gitlab-ci.yml) | **In Progress** |
| **Phase 2** | Scheduled Drift Detection pipeline (tofu plan -detailed-exitcode) & alerting | Planned |
| **Phase 3** | Proxmox provider integration (environments/proxmox-prod — Dev-Ops-16 Aegis Nodes) | Planned |
| **Phase 4** | Migrate from static ARM_CLIENT_SECRET to GitLab OIDC / Azure Workload Identity Federation | Planned |

---

## 5. Documentation & Operational Runbooks

- **Architecture & Decisions:** [docs/architecture.md](docs/architecture.md) | [docs/decisions.md](docs/decisions.md) | [docs/build-log.md](docs/build-log.md) | [docs/build-plan.md](docs/build-plan.md) | [docs/changelog.md](docs/changelog.md) | [docs/lessons-learned.md](docs/lessons-learned.md)
- **Discovery & Baselines:** [docs/discovery/azure-finops-baseline.md](docs/discovery/azure-finops-baseline.md) | [docs/discovery/proxmox-aegis-baseline.md](docs/discovery/proxmox-aegis-baseline.md)
- **State Security & Drift:** [docs/state-security/gitlab-http-backend.md](docs/state-security/gitlab-http-backend.md) | [docs/state-security/opentofu-encryption.md](docs/state-security/opentofu-encryption.md) | [docs/drift-detection/scheduled-pipeline-design.md](docs/drift-detection/scheduled-pipeline-design.md)
- **Operator Runbooks:** [docs/runbooks/mr-workflow.md](docs/runbooks/mr-workflow.md) | [docs/runbooks/state-recovery.md](docs/runbooks/state-recovery.md) | [docs/runbooks/drift-remediation.md](docs/runbooks/drift-remediation.md)

---

## 6. Live Production Evidence (screenshots/)

### GitLab CI/CD Pipeline (validate -> plan -> manual apply)
*Add screenshot once Phase 1 pipeline completes:* ![GitLab CI/CD Pipeline](screenshots/gitlab-pipeline-pass.png)

### Encrypted State Backend Verification
*Add screenshot once initial state is pushed:* ![GitLab Encrypted State](screenshots/gitlab-http-state.png)

### Scheduled Drift Detection (tofu plan -detailed-exitcode)
*Add screenshot once Phase 2 is live:* ![Drift Detection](screenshots/drift-detection-check.png)
