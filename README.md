# Homelab Showcase

A sanitised slice of my homelab: real infrastructure code, with anything that identifies the actual estate stripped out.

Networking and infrastructure are what I care about, AI is the newer interest. Most of what's here started the same way: a new piece of hardware or a new problem, then automation built properly around it instead of a one-off fix. Less upkeep, tighter security, that's the actual goal. AI has a place in that, but only to trigger things and read state back, never to hold the keys.

See [`ARCHITECTURE.md`](ARCHITECTURE.md) for how the pieces below actually fit together on the estate — VLAN layout, provisioning flow, where CI and secrets decryption happen.

## What's here

| Folder | Stack | What it demonstrates |
|---|---|---|
| [`terraform/`](terraform) | Terraform, `bpg/proxmox` provider | Three reusable modules (VM, LXC, app-container) plus real usage examples, including RBAC/ACL for a monitoring service account scoped to least privilege |
| [`ansible/`](ansible) | Ansible | Five playbooks: SSH hardening, baseline config, patch reporting, unattended security upgrades, and a sequential fail-stop backup job that reads live Proxmox schedule config to pick the right storage target per guest |
| [`k8s-manifests/`](k8s-manifests) | Kubernetes (k3s), SOPS, Helm | CI runners (Forgejo Actions, DinD), SOPS-encrypted secrets via `sops-secrets-operator`, and a Cloudflare DDNS updater, with a fabricated example secret showing the encrypted format |

## Notes

- Everything here is pulled from a real, running estate, not built to look good for a repo.
- IPs, domains, and hostnames are scrubbed. The engineering judgment in the comments isn't.
- `secret.enc.yaml` in `k8s-manifests/cloudflare-ddns/` is a fabricated example, not a real secret or a real key. It's there to show the SOPS + age pattern, not to prove anything about my actual estate.
