# Cluster API tools and the Podman engine they talk to, on every host.
# kube-bench and the `oc` CLI are in kubernetes.nix, next to kubectl.
{ config, pkgs, ... }:
{
  home.packages = with pkgs; [
    kind # Cluster API management cluster - run here, not in the openstack-lab
    clusterctl # devcontainer: its nested Docker-in-Docker has no working NAT/DNS
    # for bridge-networked containers (iptables disabled - see its Dockerfile),
    # which kind needs and kolla-build (network_mode=host) doesn't. The host's
    # own Podman (docker-compat socket) already works fine for this.
  ];

  # `kind` autodetects a provider from whichever of `docker`/`podman` is on
  # PATH; force Podman explicitly rather than relying on the `docker` alias.
  home.sessionVariables.KIND_EXPERIMENTAL_PROVIDER = "podman";
}
