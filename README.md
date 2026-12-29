# Homelab Showcase

Networking and infrastructure are what I care about, AI is the newer interest. Most of what's here started the same way: a new piece of hardware or a new problem, then automation built properly around it instead of a one-off fix. The goal is less upkeep and tighter security. AI has a place in that, but only to trigger things and read state back, never to hold the keys.

See [`ARCHITECTURE.md`](ARCHITECTURE.md) for how the pieces below fit together: VLAN layout, provisioning flow, where CI and secrets decryption happen.

## What's here

| Folder | Stack | What's in it |
|---|---|---|
| [`network/`](network) | UniFi, VLANs, zone firewall | Segmentation design, firewall policy, switch port naming and a script that checks what each VLAN can reach |
| [`terraform/`](terraform) | Terraform, `bpg/proxmox` provider | Three reusable modules (VM, LXC, app-container) plus real usage examples, including roles and ACLs, with a separate service account for monitoring |
| [`ansible/`](ansible) | Ansible | Five playbooks: SSH hardening, baseline config, patch reporting, unattended security upgrades, and a backup job that runs one guest at a time, stops at the first failure and reads live Proxmox schedule config to pick the right storage target per guest |
| [`k8s-manifests/`](k8s-manifests) | Kubernetes (k3s), SOPS, Helm | CI runners (Forgejo Actions with Docker-in-Docker), secrets encrypted with SOPS (a tool that scrambles only the secret values in a file) and decrypted by `sops-secrets-operator`, and a dynamic DNS updater that keeps a Cloudflare record on a changing public IP, with a fabricated example secret showing the encrypted format |

## Notes

- The code is adapted from a running homelab.
- Hostnames, addresses, domains, account names and IDs are invented. The comments explaining each decision are kept.
- `secret.enc.yaml` in `k8s-manifests/cloudflare-ddns/` is a fabricated example, not a real secret or a real key. It's there to show the SOPS + age pattern.
