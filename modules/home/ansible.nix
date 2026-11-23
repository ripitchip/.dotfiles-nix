{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  options.my.ansible.enable = lib.mkEnableOption "Ansible, for testing playbook runs against local libvirt VMs";

  config = lib.mkIf config.my.ansible.enable {
    home.packages = [ pkgs.ansible ];

    home.persistence.${osConfig.my.impermanence.persistPath}.directories = [
      ".ansible" # retry files, fact cache, galaxy-installed roles/collections
    ];
  };
}
