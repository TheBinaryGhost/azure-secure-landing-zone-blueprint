# Azure Secure Landing Zone & Enterprise Migration Blueprint

A three-tier Microsoft Azure enterprise cloud migration and secure landing zone reference architecture featuring **zero public SSH/RDP exposure**, **subnet-level NSG micro-segmentation**, **controlled NAT egress**, **autoscaling application compute**, **CIS Microsoft Azure Foundations Benchmark alignment**, and **starter reference Terraform IaC**.

> **Reference IaC Notice:** Files under `terraform/` are **reference starter Terraform** translated from the documented three-tier Azure landing zone architecture using non-sensitive example variables. Configure a remote state backend and validate in a non-production subscription before deploying.

---

## Reference Architecture Topology

Three-tier Azure migration topology with isolated workload subnets, dedicated NSGs, private Bastion access, and controlled NAT egress:

![Azure Three-Tier Secure Landing Zone Architecture](diagrams/azure-architecture.png)

```mermaid
flowchart LR
    Internet(("Internet")) -->|"TCP 80 / 443"| WebPIP["Public IP<br/>(Web Tier)"]
    Admin(("Admin Operator")) -->|"HTTPS 443 (Browser)"| Bastion["Azure Bastion<br/>AzureBastionSubnet 10.0.4.0/24"]

    subgraph RG["Resource Group: org-prod-rg"]
        subgraph VNET["Virtual Network: org-prod-vnet (10.0.0.0/16)"]
            subgraph WEBSN["web-subnet (10.0.1.0/24) + NSG"]
                WebPIP --> WebVM["Web VM<br/>Ubuntu 24.04 LTS / Nginx"]
            end

            subgraph APPSN["app-subnet (10.0.2.0/24) + NSG"]
                ILB["Internal Load Balancer<br/>Frontend: 10.0.2.5"] --> VMSS["App VM Scale Set<br/>Backend Service (:5000)"]
            end

            subgraph DBSN["db-subnet (10.0.3.0/24) + NSG"]
                DBVM["Database VM<br/>Ubuntu 24.04 LTS / MySQL (:3306)"]
            end

            Bastion -.->|"Private SSH 22"| WebVM
            Bastion -.->|"Private SSH 22"| VMSS
            Bastion -.->|"Private SSH 22"| DBVM

            WebVM -->|"TCP 5000"| ILB
            VMSS -->|"TCP 3306"| DBVM
        end

        Storage["Storage Account (Blob)<br/>Logs, Backups & Static Files<br/>(Private Endpoint Roadmap)"]
        NAT["NAT Gateway + NAT Public IP<br/>Controlled Outbound Egress"]

        WebVM -.->|"Static assets"| Storage
        APPSN -->|"Egress only"| NAT
        DBSN -->|"Egress only"| NAT
    end
```

---

## Network Segmentation & Traffic Matrix

| Subnet | CIDR | Attached Controls | Key Inbound Policy | Outbound / Egress |
| --- | --- | --- | --- | --- |
| `web-subnet` | `10.0.1.0/24` | `web-nsg`, Public IP | TCP `80`, `443` from Internet; TCP `22` from `AzureBastionSubnet` only | Default + Storage access (harden to Private Endpoint) |
| `app-subnet` | `10.0.2.0/24` | `app-nsg`, Internal LB (`10.0.2.5`), NAT GW | TCP `5000` from `web-subnet` only; TCP `22` from `AzureBastionSubnet` only | Controlled egress via NAT Gateway |
| `db-subnet` | `10.0.3.0/24` | `db-nsg`, NAT GW | TCP `3306` from `app-subnet` only; TCP `22` from `AzureBastionSubnet` only | Controlled egress via NAT Gateway |
| `AzureBastionSubnet` | `10.0.4.0/24` | Azure Bastion managed service | HTTPS `443` (Azure Bastion required control plane rules) | Private SSH `22` into workload subnets |

*Design hardening note:* In the initial reference configuration, inbound TCP `5000` is restricted strictly to `app-subnet` from `web-subnet` (never exposed on the web tier), and MySQL should be narrowed to its private interface IP or replaced with Azure Database for MySQL – Flexible Server.

---

## Security-by-Design Highlights

- **Zero Public SSH/RDP:** Administrative access flows exclusively through Azure Bastion over HTTPS (`443`), eliminating internet-facing port `22`/`3389` brute-force and scanning exposure.
- **Tiered Network Segmentation:** Dedicated subnets and NSGs isolate the public-facing Nginx web tier, elastic application VMSS tier, and private MySQL database tier.
- **Controlled Outbound Egress:** `app-subnet` and `db-subnet` route outbound traffic (OS patching, package updates) through a NAT Gateway without assigning public IPs to private VMs.
- **Elastic Availability:** Internal Standard Load Balancer (`10.0.2.5`) distributes requests across the App VM Scale Set to absorb peak traffic spikes and node failures.
- **Hybrid & Service Model Rationale:** IaaS handles custom compute and isolated networking; SaaS handles collaboration and identity (Microsoft Entra ID / Microsoft 365); hybrid connectivity keeps regulated enterprise workloads on-premises where required.

---

## Cost & Risk Trade-Offs (From Architecture Review)

| Decision | Benefit | Trade-Off / Risk |
| --- | --- | --- |
| Single-VM Web & DB tiers (non-HA) | Lower pilot/non-production compute cost | Single point of failure for Nginx frontend and MySQL DB; no multi-AZ failover |
| Lightweight VM SKUs & Standard storage | Predictable test budget | Latency spikes under heavy concurrency; reduced IOPS |
| Self-managed MySQL on Ubuntu VM | Full OS/config control, zero PaaS lock-in | High operational toil: manual patching, TLS, backup testing, and `0.0.0.0` bind risk |
| Azure Bastion + NAT Gateway | Eliminates public SSH/RDP and VM public IPs | Fixed monthly base cost even at low traffic (evaluate Bastion Developer SKU for non-prod) |
| Public-cloud dependency | Elastic scale, reduced CapEx | Vendor lock-in, egress fees, shared-responsibility misconfiguration risk |

---

## Hardening Roadmap

1. **Identity & Secrets (`P0`):** Enforce Microsoft Entra ID (Azure AD) MFA + Conditional Access + Privileged Identity Management (JIT); store DB credentials, TLS certs, and SSH keys in **Azure Key Vault** (never local `.pem` files).
2. **Private Data Plane (`P0`):** Attach **Private Endpoints** to Storage Account (disable public blob access) and migrate self-managed MySQL VM to **Azure Database for MySQL – Flexible Server** with private VNet integration and automated backups.
3. **Posture & Threat Detection (`P1`):** Enable **Microsoft Defender for Cloud**, **NSG Flow Logs** / VNet Flow Logs, Azure Monitor alerts, and **Azure Policy** guardrails.
4. **TLS & Edge Protection (`P1`):** Place **Azure Application Gateway with WAF** (or Azure Front Door + WAF) ahead of the web tier; terminate TLS 1.2+ with managed certificates and remove direct Web VM Public IP.
5. **Resilience & DR (`P1`):** Upgrade Storage to GRS/ZRS, deploy Web tier as a multi-AZ VMSS, and validate **Azure Backup** + **Azure Site Recovery** RPO/RTO targets.
6. **IaC Maturity (`P2`):** Migrate Terraform state to encrypted Azure Blob Storage with state locking, run `terraform validate` / `checkov` / `tfsec` in CI, and adopt pinned module versions.

---

## Alignment & Starter IaC

- **Sample Tier Application:** `app/` (`backend.py` parameterized Flask/MySQL API reading credentials from env vars + `index.html` static frontend)
- **CIS Azure Foundations Alignment:** [docs/cis-azure-alignment.md](docs/cis-azure-alignment.md)
- **Architecture Diagrams:** [diagrams/azure-architecture.png](diagrams/azure-architecture.png) & [diagrams/README.md](diagrams/README.md)
- **Starter Terraform Files:** `terraform/`
  - `versions.tf`, `variables.tf`, `main.tf`, `outputs.tf`, `terraform.tfvars.example`

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # edit locally; *.tfvars is gitignored
terraform init -backend=false
terraform fmt -check
terraform validate
```

*(Note: Run `terraform fmt -check && terraform validate` in an environment with Terraform CLI ≥1.5.0 installed before deployment; local Terraform CLI validation was not executed in this release.)*

---

## Portfolio Cross-Links

- Profile: [TheBinaryGhost](https://github.com/TheBinaryGhost)
- Detection Engineering Benchmark: [network-anomaly-detection-cicids](https://github.com/TheBinaryGhost/network-anomaly-detection-cicids)
- Application Security Blueprint: [flask-secure-auth-blueprint](https://github.com/TheBinaryGhost/flask-secure-auth-blueprint)
- GRC / DFIR Case Studies: [cybersecurity-grc-case-studies](https://github.com/TheBinaryGhost/cybersecurity-grc-case-studies)

## License

Released under the [MIT License](LICENSE).
