{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.libvirt.enable = lib.mkEnableOption "libvirt/QEMU virtualisation, for testing Ansible runs against VMs";

  # A NixOS module rather than a home one: the daemon and group membership
  # for /run/libvirt/libvirt-sock can only be granted at the system level.
  config = lib.mkIf config.my.libvirt.enable {
    virtualisation.libvirtd = {
      enable = true;
      qemu.package = pkgs.qemu_kvm;
    };

    programs.virt-manager.enable = true;

    environment.systemPackages = [ pkgs.cloud-utils ];

    users.users.${config.my.user.name}.extraGroups = [ "libvirtd" ];

    # VM disks/networks live in /var/lib/libvirt; / is a tmpfs, so without
    # this they'd vanish on every reboot.
    environment.persistence.${config.my.impermanence.persistPath}.directories = [
      "/var/lib/libvirt"
    ];
  };
}
