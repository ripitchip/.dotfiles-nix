{ config, lib, ... }:
{
  options.my.podman.enable = lib.mkEnableOption "Podman";

  # A NixOS module rather than a home one: the docker-compat socket and group
  # membership for it can only be granted at the system level.
  config = lib.mkIf config.my.podman.enable {
    virtualisation.podman.enable = true;
    virtualisation.podman.dockerCompat = true; # aliases the `docker` command to podman
    virtualisation.podman.dockerSocket.enable = true; # /run/docker.sock, for kind/clusterctl/skopeo

    boot.kernelModules = [
      "iptable_nat"
      "ip6table_nat"
      "br_netfilter"
      "overlay"
    ];

    users.users.${config.my.user.name}.extraGroups = [ "podman" ];

    # Images/containers live in /var/lib/containers; / is a tmpfs, so without
    # this they'd vanish on every reboot.
    environment.persistence.${config.my.impermanence.persistPath}.directories = [
      "/var/lib/containers"
    ];
  };
}
