# home-example: the home side, as fragments

Site files, inventory, policy and `.sops.yaml` of the example instance of
[`davcs86/homelab-proxmox`](https://github.com/davcs86/homelab-proxmox) (`examples/instance-home/`), copied here from its
newest release by this template's `refresh` workflow. Everything in it is invented, as in the rest of the template.

**Nothing reads this folder.** No workflow, play or check of the instance looks in it, so an instance with only an edge
is untouched by it, and you may delete it. It holds no `secrets/` and no `tenants/`.

Use it when the instance gains a home side (a Proxmox node, a database host, app VMs): copy what you need by hand into
the instance's own files, with your values, following `homelab-proxmox`'s runbooks:

| Here | Goes into | Runbook |
|---|---|---|
| `nodes/example.yml` | `nodes/<site>.yml`, one per Proxmox site | `docs/runbooks/proxmox-nodes.md`, `docs/runbooks/new-node-checklist.md` |
| `inventory/hosts.yml`: the `proxmox_hosts`, `database`, `apps` and `guests` groups | `inventory/hosts.yml` | the same, and `docs/runbooks/db-host.md`, `docs/runbooks/deploy-compose-app.md` |
| `inventory/group_vars/`: the home values (`edge_monitors`, the DB and app settings) | `inventory/group_vars/` | `docs/runbooks/home-side.md` |
| `inventory/known_hosts` | `inventory/known_hosts`, with your hosts' keys | `docs/runbooks/proxmox-nodes.md` |
| `policy/policy.hujson`: the home tags, grants and tests | `policy/policy.hujson` | `docs/runbooks/proxmox-nodes.md` |
| `.sops.yaml`: the node's two rules, before the default rule | `.sops.yaml`, with your recipients | `docs/runbooks/proxmox-nodes.md` |

The home side also needs the config repository's callers of `homelab-proxmox`'s workflows (`home-*.yml`); its README
lists them.

Do not edit the copies here: the next `refresh` replaces `nodes/`, `inventory/`, `policy/` and `.sops.yaml`. This README
is the template's own and stays.
