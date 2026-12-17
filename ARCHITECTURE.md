# Architecture

How the pieces in this repo fit together on the actual estate. Addressing and hostnames below are illustrative, not real — same scrub rules as everywhere else.

```mermaid
%%{init: {"flowchart": {"padding": 20, "nodeSpacing": 60, "rankSpacing": 60}}}%%
flowchart TD
    GW(["Router / firewall"])

    subgraph MGMT["Management VLAN"]
        PVE["Proxmox host"]
    end

    subgraph SVC["Services VLAN"]
        TF{{"Terraform<br/>provisions VMs/LXCs"}}
        ANS{{"Ansible<br/>configures guests"}}
        K1["k3s-node-01"]
        K2["k3s-node-02"]
    end

    subgraph K3S["k3s cluster"]
        RUNNER{{"Forgejo Actions runner<br/>(CI, Docker-in-Docker)"}}
        SOPS{{"sops-secrets-operator"}}
        DDNS{{"Cloudflare DDNS updater"}}
    end

    CF(["Cloudflare<br/>(DNS, external)"])
    GIT(["Git server<br/>(source of truth)"])

    GW --> MGMT
    GW --> SVC
    PVE --> TF
    TF --> ANS
    ANS --> K1
    ANS --> K2
    K1 --> K3S
    K2 --> K3S
    GIT -.->|"triggers CI"| RUNNER
    RUNNER -.->|"applies manifests"| K3S
    SOPS -.->|"decrypts secrets at runtime"| K3S
    DDNS -->|"updates record"| CF

    style GW fill:#c0c4cc,stroke:#c0c4cc,color:#333
    style PVE fill:#1C71D8,stroke:#1C71D8,color:#fff
    style K1 fill:#1C71D8,stroke:#1C71D8,color:#fff
    style K2 fill:#1C71D8,stroke:#1C71D8,color:#fff
    style TF fill:#26A269,stroke:#26A269,color:#fff
    style ANS fill:#26A269,stroke:#26A269,color:#fff
    style RUNNER fill:#26A269,stroke:#26A269,color:#fff
    style SOPS fill:#F5BC18,stroke:#F5BC18,color:#000
    style DDNS fill:#26A269,stroke:#26A269,color:#fff
    style CF fill:#c0c4cc,stroke:#c0c4cc,color:#333
    style GIT fill:#c0c4cc,stroke:#c0c4cc,color:#333
```

**Flow:** a router/firewall separates a management VLAN (the Proxmox host itself) from a services VLAN (everything Proxmox hosts). Terraform provisions VMs and LXCs against the Proxmox API; Ansible then configures them — hardening, patching, baseline config. Two of those guests are k3s nodes. The cluster runs a self-hosted CI runner that picks up jobs from the git server and applies manifests back into the cluster, `sops-secrets-operator` decrypts secrets in place at runtime (no plaintext ever touches git), and a small DDNS job keeps an external DNS record pointed at this network.

## Design decisions

- **Proxmox + Terraform over click-ops.** Every VM/LXC is reproducible from code; rebuilding a node means re-running `terraform apply`, not remembering what was clicked in a GUI two years ago.
- **Ansible for config, Terraform for infra.** Kept deliberately separate — Terraform owns "does this guest exist and what are its resources," Ansible owns "what's running on it and how is it hardened." Mixing the two makes both harder to reason about.
- **k3s over full Kubernetes.** Homelab scale doesn't need the control-plane overhead of a full HA cluster; k3s gives the same manifest/CRD model without it.
- **Secrets encrypted at rest, decrypted in-cluster.** SOPS + age means the git history is safe to read even if the repo leaks — there's nothing to extract without the private key, which never leaves the cluster.
- **VLAN segmentation over flat networking.** Management plane (hypervisor) is on a different VLAN to everything it hosts, so a compromised guest doesn't get a free route to the thing that controls all the guests.
