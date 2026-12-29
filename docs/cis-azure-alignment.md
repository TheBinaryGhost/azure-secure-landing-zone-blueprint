# CIS Microsoft Azure Foundations Benchmark Alignment

Alignment checklist mapping documented landing-zone design decisions and recommended follow-ups to the **CIS Microsoft Azure Foundations Benchmark** (Sections 1–9).

Status legend:
- **Designed** — Addressed in the architecture & starter Terraform
- **Partial** — Conceptually included; requires production hardening
- **Roadmap** — Not implemented in source prototype; recommended prior to production

| CIS Domain | Control Theme | Architecture / IaC Status | Evidence / Hardening Action |
| --- | --- | --- | --- |
| 1. Identity & Access Management | MFA & Conditional Access for privileged users | **Roadmap** | Mentioned in governance section; enforce Entra ID MFA, disable legacy auth, apply PIM JIT |
| 1. Identity & Access Management | RBAC least privilege (no standing broad Owner) | **Partial** | Resource-group scoping designed; enforce custom/least-privilege roles and access reviews |
| 2. Microsoft Defender for Cloud | Enable Defender plans for Servers, Storage, Databases | **Roadmap** | Documented as CSPM target; enable in production subscription via `azurerm_security_center_subscription_pricing` |
| 3. Storage Accounts | Secure transfer required (HTTPS only) | **Designed** | `https_traffic_only_enabled = true` and `min_tls_version = "TLS1_2"` in starter Terraform |
| 3. Storage Accounts | Disable public blob access & restrict via Private Endpoint | **Designed (IaC) / Roadmap (Source)** | Starter Terraform sets `allow_nested_items_to_be_public = false`; deploy Private Endpoint & disable public network access |
| 3. Storage Accounts | Redundant storage & encryption with CMK | **Partial** | Platform encryption (SSE) baseline; evaluate GRS/ZRS + Key Vault Customer-Managed Keys for regulated data |
| 3. Storage Accounts | Soft delete for blobs/containers | **Roadmap** | Enable 7–30 day soft delete and versioning for backup integrity |
| 4. Database Services | Avoid self-managed MySQL exposed via `0.0.0.0` bind | **Roadmap** | Source prototype bound MySQL to `0.0.0.0` behind DB NSG; migrate to Private MySQL Flexible Server with TLS enforced |
| 5. Logging & Monitoring | Activity Log retention & diagnostic settings | **Roadmap** | Forward Activity Logs, NSG/VNet Flow Logs, and Key Vault logs to Log Analytics Workspace (≥90 days) |
| 6. Networking | Restrict SSH (`22`) and RDP (`3389`) from Internet (`0.0.0.0/0`) | **Designed** | Zero public SSH/RDP; administrative access strictly via Azure Bastion over HTTPS |
| 6. Networking | Isolate workload tiers via subnets + dedicated NSGs | **Designed** | Dedicated `web-nsg`, `app-nsg`, and `db-nsg` with least-privilege port rules (`80/443`, `5000`, `3306`) |
| 6. Networking | NSG Flow Logs / Traffic Analytics enabled | **Roadmap** | Attach Network Watcher flow logs to `web-nsg`, `app-nsg`, and `db-nsg` |
| 6. Networking | Controlled outbound egress | **Designed** | NAT Gateway attached to `app-subnet` and `db-subnet`; private VMs carry no public IPs |
| 7. Virtual Machines | Key-based SSH auth (disable password auth) | **Designed** | RSA SSH public key auth specified; store/rotate keys via Key Vault (never commit `.pem` files) |
| 7. Virtual Machines | Disk encryption & automated OS patching | **Roadmap** | Enable Encryption at Host / Azure Disk Encryption and Azure Update Manager |
| 8. Key Vault | Store secrets, keys, and certs with purge protection & soft delete | **Roadmap** | Provision Key Vault with RBAC authorization, soft delete, purge protection, and Private Endpoint |
| 9. Governance & Tagging | Resource organization & cost tagging | **Designed** | Single RG boundary with consistent tags (`environment`, `owner`, `managed_by`, `data_classification`) in starter Terraform |

---

## Disclaimer

This checklist tracks architectural alignment only—it is **not** a formal CIS compliance attestation or automated Defender/ScoutSuite scan output. Run automated posture scanning (`az security`, Prowler, or ScoutSuite) against a live deployment before claiming control effectiveness.
