# Homelab Showcase

A sanitised slice of my homelab: real infrastructure code, with anything that identifies the actual estate stripped out.

I have a deep fascination for networking and infrastructure, and more recently AI. I build dynamic, timeless workflows that need minimal maintenance and maximum security. AI assists and builds here. It doesn't control; it only triggers and reads.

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
