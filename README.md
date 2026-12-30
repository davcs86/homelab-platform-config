# homelab-platform-config (template)

A starting point for an instance of [`davcs86/homelab-platform`](https://github.com/davcs86/homelab-platform): one
DigitalOcean droplet running headscale, Caddy, Gatus, ntfy and your tenants. This repository holds **your** values,
secrets (encrypted) and tenants; the platform's code runs from the commit its workflows pin.

Everything here is invented: names are on `example.com`, addresses are documentation ranges, and `secrets/` holds
fake values encrypted with a public test key. Replace all of it.

Why the platform, its home side and your values are separate repositories:
[How this is built](https://github.com/davcs86/homelab-platform/blob/main/docs/how-this-is-built.md).

## Set up

1. **Create a private repository from this template** (Use this template → Create a new repository → Private).
2. **Fill the values** in `inventory/group_vars/all/main.yml`: domain, hostnames, DigitalOcean size and region, your SSH
   public keys, rate limits, monitoring. `schemas/instance.schema.json` in the platform lists each required value and
   its type; the `check-instance` workflow reports a missing or mistyped one by name. Set `inventory/hosts.yml` and
   `policy/policy.hujson` (headscale tags and grants) to match.
3. **Keys, secrets and settings**: follow the platform's *Rebuild from scratch* section
   ([README](https://github.com/davcs86/homelab-platform#rebuild-from-scratch)): five ed25519 keys, your recipients in
   `.sops.yaml`, the `production` environment (its secrets, and a required reviewer) and the repository settings.
   In a private repository GitHub [doesn't enforce the reviewer](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments)
   on the Free, Pro and Team plans, nor a ruleset on Free.
   Also create the **`PUSH_TOKEN`** secret in the `production` environment: `init-secrets`, `node-admin` and `deploy` commit
   state to `main` with it, and stop at their first step without it ("main only accepts PRs: set the PUSH_TOKEN secret").
   It is a fine-grained personal access token of yours: only this repository, **Contents: Read and write**, with an expiry. Restrict
   `production` to `main` first, and put the Repository admin role on the bypass list of the ruleset that makes `main` PR-only.
   Steps and failure messages:
   [github-push-token.md](https://github.com/davcs86/homelab-platform/blob/main/docs/runbooks/github-push-token.md).
4. **Run `init-secrets`** (Actions). It generates and encrypts the instance's secrets and commits them, replacing the fake ones.
5. **Run `deploy`** with mode `provision`, then `bootstrap`, then `tailnet` for every run after. `deploy` asks you to type
   the edge host's name as `inventory/hosts.yml` spells it.
6. **Run `verify`** (and add a `schedule:` to it and to `bump-tenants` if you want them daily; neither runs on a timer).
7. **Run `backup-drill`** once backups are set up: `verify` does not test a restore; this takes a backup and restores it
   into a scratch container.

`check-instance` runs on every pull request and push; it needs no secret.

## Updating the platform

Every workflow here calls the platform's reusable workflow at one full commit (`uses: davcs86/homelab-platform/...@<sha>`).
`bump-platform` opens one pull request moving them all weekly, to the newest release; review the platform's release notes,
merge, and run `deploy`. It needs the `platform-bump` environment and its `PLATFORM_BUMP_TOKEN` secret:
[github-push-token.md § The platform bump token](https://github.com/davcs86/homelab-platform/blob/main/docs/runbooks/github-push-token.md#the-platform-bump-token).

## This template

`refresh` copies the newest release's example instance over the template weekly (not `.github/`, not this README). It also copies the home-side fragments of `homelab-proxmox`'s newest release into `home-example/`, a folder nothing reads: see its README when the instance gains a Proxmox node, a database host or app VMs. It runs only in the template itself, never in a repository created from it. It pushes to `main` with `REFRESH_TOKEN`, a secret of the `refresh` environment (restricted to `main`): a fine-grained token of the owner with Contents: write on this repository only, since `main` takes pull requests only and the owner's role is on the ruleset's bypass list.
`bump-platform` is the reverse: it never runs here, so the template's callers move to a new platform release by a pull request.
