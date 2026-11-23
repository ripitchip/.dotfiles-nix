# Kubeconfig for the "homelab" cluster (CAPI/CAPO, running on the
# openstack-lab cloud) - the whole file is secret (embedded client cert +
# key, no single reusable field like openstack's admin password), so it's
# stored as one opaque sops secret instead of built from a template.
{ config, lib, ... }:
let
  user = config.my.user.name;
  home = "${config.my.impermanence.persistPath}/home/${user}";
in
{
  options.my.homelabKubeconfig.enable = lib.mkEnableOption "homelab (CAPI/CAPO) cluster kubeconfig at ~/.kube/homelab.yaml";

  config = lib.mkIf config.my.homelabKubeconfig.enable {
    sops.secrets."kubernetes/homelab-kubeconfig" = {
      owner = user;
      mode = "0600";
      path = "${home}/.kube/homelab.yaml";
    };
  };
}
