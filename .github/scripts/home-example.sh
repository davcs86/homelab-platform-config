#!/usr/bin/env bash
# home-example.sh check | refresh <examples/instance-home of a homelab-proxmox checkout>
# home-example/ holds the home-side fragments of homelab-proxmox's example instance (site files, inventory, policy,
# .sops.yaml) to copy into an instance by hand. Nothing reads it: an edge-only instance is untouched. Never its secrets/
# or tenants/.
set -euo pipefail
cd "$(dirname "$0")/../.."
dir=home-example
parts=(nodes inventory policy .sops.yaml)

check() {
  local rc=0 p extra
  [ -f "$dir/README.md" ] || { echo "FAIL: $dir/README.md is missing"; rc=1; }
  for p in "${parts[@]}"; do
    [ -e "$dir/$p" ] || { echo "FAIL: $dir/$p is missing"; rc=1; }
  done
  [ -d "$dir" ] || return "$rc"
  extra="$(find "$dir" \( -name secrets -o -name tenants \) -print)"
  [ -z "$extra" ] || { echo "FAIL: $dir holds secrets/ or tenants/:"; echo "$extra"; rc=1; }
  extra="$(find "$dir" -mindepth 1 -maxdepth 1 ! -name README.md ! -name nodes ! -name inventory ! -name policy ! -name .sops.yaml -print)"
  [ -z "$extra" ] || { echo "FAIL: $dir holds more than its README and the four fragments:"; echo "$extra"; rc=1; }
  [ "$rc" -ne 0 ] || echo "PASS: $dir holds its README, ${parts[*]} and nothing else"
  return "$rc"
}

refresh() {
  local src="$1" p
  for p in "${parts[@]}"; do
    [ -e "$src/$p" ] || { echo "home-example: $src/$p is missing; nothing copied" >&2; exit 1; }
  done
  mkdir -p "$dir"
  for p in "${parts[@]}"; do
    rm -rf "${dir:?}/$p"
    cp -R "$src/$p" "$dir/$p"
  done
}

case "${1:-}" in
  check) [ "$#" -eq 1 ] || { echo "usage: home-example.sh check" >&2; exit 2; }; check ;;
  refresh) [ "$#" -eq 2 ] || { echo "usage: home-example.sh refresh <instance-home dir>" >&2; exit 2; }; refresh "$2" ;;
  *) echo "usage: home-example.sh check | refresh <instance-home dir>" >&2; exit 2 ;;
esac
