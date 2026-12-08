# Docker to Podman Migration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the Docker NixOS module with a rootful Podman module (Docker-CLI-compatible), on host `desktop`.

**Architecture:** One NixOS module (`modules/nixos/docker.nix` → `modules/nixos/podman.nix`) swaps `virtualisation.docker` for `virtualisation.podman` with `dockerCompat` (so `docker` keeps working as a CLI alias) and `dockerSocket.enable` (so tools that talk to `/run/docker.sock`, e.g. a Docker SDK client, keep working). Rootful was chosen over rootless because `kind` and `kolla-build` on this host rely on host-level bridge/NAT networking that rootless Podman (slirp4netns/pasta) doesn't reliably provide — see the conversation that preceded this plan (no separate design doc; this is a small, single-file change). `kind` additionally needs `KIND_EXPERIMENTAL_PROVIDER=podman` to use its native Podman provider instead of guessing from the `docker` alias.

**Tech Stack:** NixOS modules, home-manager, nixpkgs `virtualisation.podman` / `virtualisation.containers`.

**Spec:** Agreed in conversation (brainstorming skill, small-change path) — no separate design doc file.

## Global Constraints

- Keep the existing option naming convention: `my.<thing>.enable` (`lib.mkEnableOption`).
- Preserve existing behavior being replaced 1:1 where Podman has an equivalent: insecure homelab registry `10.0.10.5:5000`, the four kernel modules (`iptable_nat`, `ip6table_nat`, `br_netfilter`, `overlay`), and persistence of container storage across the tmpfs root (impermanence).
- Do not run `nixos-rebuild switch` (disruptive: restarts services, may kill running containers) — verification stops at `nixos-rebuild build`, and the user runs `switch` themselves when ready.
- Do not touch `home/thomas.nix` uncommitted changes already in the working tree (kube-bench/openshift/skopeo additions, `OS_CLOUD` var) — unrelated in-progress work.

## Review Focus

- Docker group membership silently dropped: the old module adds the user to `docker`; the new one must add them to `podman` (needed for the dockerCompat socket) or `docker system`-style commands will fail with a permissions error after `switch`.
- Insecure registry dropped silently: Podman's insecure-registry config lives under `virtualisation.containers.registries.insecure`, a different option tree than Docker's daemon settings — easy to miss and end up unable to pull from `10.0.10.5:5000`.
- Persistence path mismatch: Podman's default storage graphroot is `/var/lib/containers/storage`, not `/var/lib/docker` — if the impermanence directory list still says `/var/lib/docker`, all pulled images/containers vanish on next boot.
- `kind` provider auto-detection: `kind` may detect the `docker` alias and use the Docker provider code path against a binary that isn't really Docker, instead of its purpose-built Podman provider — set `KIND_EXPERIMENTAL_PROVIDER=podman` explicitly rather than relying on autodetection.
- Leftover `my.docker.enable` / stale "Docker" wording in comments or other hosts after the rename would silently no-op (option no longer exists → eval error) or mislead the next reader — grep for `docker` after the edit, not just in the files touched.

---

### Task 1: Replace the Docker module with Podman

**Files:**
- Create: `modules/nixos/podman.nix` (content below; then `git mv` the old file's history onto it)
- Delete: `modules/nixos/docker.nix`
- Modify: `modules/nixos/default.nix:12` (`./docker.nix` → `./podman.nix`)
- Modify: `hosts/desktop/default.nix:15` (`docker.enable = true;` → `podman.enable = true;`)
- Modify: `home/thomas.nix` (comment above `clusterctl`/`kind`, lines ~106-109; add `KIND_EXPERIMENTAL_PROVIDER` session variable near the existing `OS_CLOUD` one at line ~133)

**Interfaces:**
- Produces: option `my.podman.enable` (bool, replaces `my.docker.enable`, which must no longer exist anywhere in the tree).

- [ ] **Step 1: Write `modules/nixos/podman.nix`**

```nix
{ config, lib, ... }:
{
  options.my.podman.enable = lib.mkEnableOption "Podman";

  # A NixOS module rather than a home one: the `podman` group membership
  # for /run/docker.sock can only be granted at the system level.
  config = lib.mkIf config.my.podman.enable {
    virtualisation.podman.enable = true;
    virtualisation.podman.dockerCompat = true; # `docker` CLI aliases to `podman`
    virtualisation.podman.dockerSocket.enable = true; # serves /run/docker.sock for Docker-API clients
    virtualisation.containers.registries.insecure = [ "10.0.10.5:5000" ];

    boot.kernelModules = [ "iptable_nat" "ip6table_nat" "br_netfilter" "overlay" ];

    users.users.${config.my.user.name}.extraGroups = [ "podman" ];

    # Images/containers live in /var/lib/containers; / is a tmpfs, so without
    # this they'd vanish on every reboot.
    environment.persistence.${config.my.impermanence.persistPath}.directories = [
      "/var/lib/containers"
    ];
  };
}
```

- [ ] **Step 2: Remove `modules/nixos/docker.nix`**

Use `git mv modules/nixos/docker.nix modules/nixos/podman.nix` first (so history follows the file), then overwrite its content with Step 1's, instead of a separate create+delete — avoids a diff that looks like an unrelated delete and an unrelated add.

- [ ] **Step 3: Update `modules/nixos/default.nix:12`**

Change `./docker.nix` to `./podman.nix` in the `imports` list.

- [ ] **Step 4: Update `hosts/desktop/default.nix:15`**

Change `docker.enable = true;` to `podman.enable = true;` under `my = { ... }`.

- [ ] **Step 5: Update the Docker comment and add the kind provider variable in `home/thomas.nix`**

Replace the comment block above `clusterctl` (currently ending in "The host's own Docker already works fine for this.") so its last line reads "The host's own Podman already works fine for this." — the rest of the comment (about the devcontainer's *nested* Docker-in-Docker) describes the devcontainer's own engine, which is unrelated and unchanged.

Add, near the existing `home.sessionVariables.OS_CLOUD` line:

```nix
  # `kind` autodetects a provider from whichever of `docker`/`podman` is on
  # PATH; force Podman explicitly rather than relying on the `docker` alias.
  home.sessionVariables.KIND_EXPERIMENTAL_PROVIDER = "podman";
```

- [ ] **Step 6: Confirm no other references to `my.docker` or the old module remain**

Run: `grep -rn "my\.docker\|docker\.nix" --include="*.nix" /home/thomas/.dotfiles`
Expected: no matches.

- [ ] **Step 7: Verify the flake evaluates and the host builds**

Run: `cd /home/thomas/.dotfiles && nix flake check --no-build && nixos-rebuild build --flake .#desktop`
Expected: both complete without error (no `switch`, no reboot/service restart).

- [ ] **Step 8: Commit**

```bash
git add modules/nixos/podman.nix modules/nixos/default.nix hosts/desktop/default.nix home/thomas.nix
git commit -m "feat(podman): replace Docker with Podman (rootful, dockerCompat)"
```

(Note: `git mv` in Step 2 already stages the rename; `git add` on the new path after editing covers the content change.)
