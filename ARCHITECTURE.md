# Architecture

How the pieces in this repo fit together. This is a simplified picture, and every name and address is invented.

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
        K1["kube-a"]
        K2["kube-b"]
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

**Flow:** a router/firewall separates a management VLAN (the Proxmox host itself) from a services VLAN (everything Proxmox hosts). Terraform provisions VMs and LXCs against the Proxmox API. Ansible then handles hardening, patching and baseline config. Two of those guests are k3s nodes. The cluster runs a self-hosted CI runner that picks up jobs from the git server and applies manifests back into the cluster, `sops-secrets-operator` decrypts secrets in place at runtime (secrets are stored encrypted in git), and a small DDNS job keeps an external DNS record pointed at this network.

## Design decisions

- **Proxmox + Terraform over manual setup.** Guests are defined in code, so their settings are written down instead of remembered from what was clicked in a GUI two years ago.
- **Ansible for config, Terraform for infra.** Kept deliberately separate. Terraform owns "does this guest exist and what are its resources." Ansible owns "what's running on it and how is it hardened." Mixing the two makes both harder to reason about.
- **k3s over full Kubernetes.** Homelab scale doesn't need the overhead of a full high-availability control plane. k3s gives the same manifest/CRD model without it.
- **Secrets encrypted at rest, decrypted in-cluster.** Secret values are encrypted with SOPS + age, so reading them from a leaked repo would also need the private key, which is not stored in git.
- **VLAN segmentation over flat networking.** Management plane (hypervisor) is on a different VLAN to everything it hosts, to limit what a compromised guest can reach on the thing that controls all the guests.
