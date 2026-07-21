# Enterprise SIP/VoIP Infrastructure on Azure — Terraform Deployment

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.0.0-844FBA?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure](https://img.shields.io/badge/Cloud-Microsoft%20Azure-0078D4?logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/)
[![Status](https://img.shields.io/badge/status-active-brightgreen)]()

Infrastructure as Code (IaC) required to deploy a professional, modular **SIP/VoIP** environment on **Microsoft Azure** using **Terraform**. The architecture is designed with strict environment isolation, implementing **FinOps** strategies and parameterized modules to ensure scalability and cost-efficiency.

---

##  Table of Contents

- [Architecture Diagram](#-architecture-diagram)
- [Terraform Modular Design (Prod vs. Staging)](#-terraform-modular-design-prod-vs-staging)
- [Repository Structure](#-repository-structure)
- [Architecture Decisions and Trade-offs](#-architecture-decisions-and-trade-offs)
- [Prerequisites](#-prerequisites)
- [Deployment Instructions](#-deployment-instructions)
- [Cleanup Instructions](#-cleanup-instructions)
- [Author](#-author)

---

## Architecture Diagram

![SIP/VoIP Architecture on Azure](https://skillimages.blob.core.windows.net/skillimages/Blankdiagram(2).png)

> The diagram illustrates the traffic flow from the **Public Load Balancer** to the **Compute** instances, the subnet isolation for the **PostgreSQL** database, and the secure injection of credentials from **Azure Key Vault**.

**Main flow components:**

1. Inbound SIP/RTP traffic reaches the **Public Load Balancer**.
2. The load balancer distributes traffic across the **Compute** instances in the public subnet.
3. Compute instances communicate with **PostgreSQL**, isolated in a private subnet with no direct internet access.
4. Credentials (passwords, certificates) are dynamically generated and securely injected from **Azure Key Vault**, avoiding plaintext secrets in code or variables.

> **Note:** place your architecture image at the root of the repository as `architecture.png` (or update the path above if you store it elsewhere, e.g. `docs/architecture.png`).

---

## Terraform Modular Design (Prod vs. Staging)

This repository implements strict environment separation using a directory-based approach (`environments/prod` and `environments/staging`) to manage distinct state files.

- The core infrastructure is abstracted into reusable, independently versioned modules: `network`, `compute`, `database`, `security`, `load-balancer`, `storage`.
- **Production**: uses high-performance SKUs (`Standard_D2s_v3`) and multiple instances for high availability and fault tolerance.
- **Staging**: overrides default module variables to deploy cost-optimized resources (`Standard_B1s`, single instance). This maintains exact architectural parity with Production for reliable testing while minimizing cloud spend.

---

##  Repository Structure

```text
.
├── architecture.png
├── environments/
│   ├── prod/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── terraform.tfvars
│   └── staging/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── terraform.tfvars
├── modules/
│   ├── network/
│   ├── compute/
│   ├── database/
│   ├── security/
│   ├── load-balancer/
│   └── storage/
└── README.md
```

---

## Architecture Decisions and Trade-offs

### 1. Compute: Virtual Machine Scale Sets (VMSS) vs. Azure Kubernetes Service (AKS)
While AKS offers advanced container orchestration, VoIP and SIP protocols rely heavily on UDP traffic and wide, dynamic port ranges for RTP media streams. Managing UDP NAT and ingress controllers in Kubernetes for SIP adds significant latency and unnecessary network complexity. VMSS was chosen because it provides direct OS-level network control, simpler Layer 4 routing, and easier packet-level troubleshooting, which is critical for real-time voice infrastructure.

### 2. Database: Azure Database for PostgreSQL Flexible Server vs. Azure SQL / CosmosDB
Trade-off: Open-source VoIP routing engines (like Kamailio or Asterisk) have native, robust integrations with PostgreSQL. Flexible Server was selected over the legacy Single Server because it offers superior high availability (Zone Redundancy), custom maintenance windows, and built-in connection pooling (PgBouncer). Migrating to CosmosDB or Azure SQL would require a complete rewrite of the application's data layer, which is impractical and falls outside the scope of infrastructure modernization.

### 3. Traffic Distribution: Azure Standard Load Balancer vs. Azure Application Gateway
Trade-off: Application Gateway operates at Layer 7, which is perfect for HTTP/HTTPS web traffic but completely incompatible with the UDP-heavy requirements of SIP and RTP media streams. The Standard Load Balancer operates at Layer 4, allowing the direct, stateless forwarding of TCP and UDP ports required by VoIP systems. This ensures minimal latency and high throughput for real-time voice packets.

### 4. Storage: Azure Storage Accounts (Blob) vs. Premium Managed Disks
Trade-off: While Managed Disks provide the necessary IOPS for the operating system and database operations, storing large volumes of unstructured data like VoIP call recordings or voicemails on them is cost-prohibitive. A standard Azure Storage Account was integrated to provide a massively scalable, low-cost solution for long-term retention and backup of media files, optimizing the overall cloud spend.

---

##  Prerequisites

| Tool | Minimum Version | Notes |
|---|---|---|
| [Terraform CLI](https://developer.hashicorp.com/terraform/install) | `>= 1.0.0` | IaC engine |
| [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) | latest stable | Authenticated via `az login` |
| Azure Subscription | active | With sufficient permissions to create resources (Owner/Contributor + Key Vault access) |

---

## 🚀 Deployment Instructions

**Step 1 — Navigate to the target environment directory**
```bash
cd environments/staging
```

**Step 2 — Initialize the working directory and load local modules**
```bash
terraform init
```

**Step 3 — Review the execution plan and validate variables**
```bash
terraform plan
```

**Step 4 — Apply the configuration to Azure**
```bash
terraform apply
```

> To deploy production, repeat the same steps inside `environments/prod`, carefully reviewing the `terraform plan` output before applying.

---

## Cleanup Instructions

To destroy the deployed resources and prevent further billing:

```bash
terraform destroy
```

>  Run this command from the same environment directory (`environments/staging` or `environments/prod`) used for the `apply`, to avoid affecting the wrong state.

---

## 📄 License

This project is distributed under the license you define (e.g., MIT). Update this section as needed.
