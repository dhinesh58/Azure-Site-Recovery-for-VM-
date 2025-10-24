# Azure Site Recovery (ASR) — Step-by-Step Setup and Real-Time Insights

## Azure Site Recovery (ASR)?

Azure Site Recovery (ASR) is Microsoft’s **Disaster Recovery as a Service (DRaaS)**  solution. It keeps your workloads running during outages by continuously replicating virtual machines to a secondary Azure region or an on-premises datacenter.

## Architecture Overview

- **Source Region**: Central India (Primary VM)
- **Target Region**: South India (Recovery Services Vault)
- **Replication Policy**: Controls retention and replication frequency
- **Recovery Services Vault (RSV)**: Acts as the central DR management and replication storage
- **Mobility Service**: Installed on each source VM for replication enablement

## Key Troubleshooting Insights

- If the **VM doesn’t appear** in the ASR blade, verify:
  - The VM is in the same **subscription**
  - The **RSV region is different** from the VM region
  - **Network connectivity** (public internet or ExpressRoute) is working
- For Linux VMs, ensure **Mobility Service** supports your **kernel version**
- Validate **NSG Outbound Rules** — ports `443` and `9443` must be open for replication

---

##  Automating ASR with Terraform (IaC)

I’ve implemented Azure Site Recovery (ASR) using **Infrastructure as Code (IaC)** with **Terraform** to automate deployment and configuration.  
This approach helps maintain **repeatability, control, and compliance** across environments.

🔗 **Here’s the source code repository:**  
[👉 https://github.com/dhinesh58/Azure-Site-Recovery-for-VM-.git](#)

---

## Summary

Azure Site Recovery provides an easy way to:
- Replicate and recover workloads during regional outages  
- Reduce downtime and data loss  
- Integrate seamlessly with Azure Monitor and Backup for a full DR strategy  

By combining **ASR + Terraform**, we can ensure:
- Automated deployment  
- Consistent configuration  
- Easy recovery testing and maintenance  

---