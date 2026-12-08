# The `openstack` CLI. clouds.yaml itself is written by the system module
# my.openstackClouds.enable (modules/nixos/openstack-clouds.nix), which every
# host imports; this only makes the CLI use the project-scoped admin cloud by
# default, so it works without sourcing an openrc.sh file first. Switch
# per-command with `--os-cloud` (e.g. kolla-admin-system for system-scoped
# operations).
{ pkgs, ... }:
{
  home.packages = [ pkgs.openstackclient ];

  home.sessionVariables.OS_CLOUD = "kolla-admin";
}
