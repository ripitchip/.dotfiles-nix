# Every module here declares options under `my.*`. Core modules are always
# active and only expose settings; feature modules are off until a host sets
# `my.<feature>.enable = true`.
{
  imports = [
    ./core
    ./android.nix
    ./asus.nix
    ./audio.nix
    ./bluetooth.nix
    ./desktop.nix
    ./podman.nix
    ./homelab-kubeconfig.nix
    ./impermanence.nix
    ./laptop.nix
    ./libvirt.nix
    ./nvidia.nix
    ./openstack-clouds.nix
    ./printing.nix
    ./sdr.nix
    ./secrets.nix
    ./steam.nix
    ./wireguard.nix
  ];
}
