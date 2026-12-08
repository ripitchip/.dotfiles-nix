# Desktop PC: NVIDIA GPU + Intel iGPU
{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../common.nix
  ];

  networking.hostName = "desktop";

  environment.systemPackages = [
    # The NVIDIA workaround sets Mesa/Zink in the executable used by the desktop launcher.
    ((pkgs.bambu-studio.override { withNvidiaGLWorkaround = true; }).overrideAttrs (old: {
      # Compiling Bambu Studio at full parallelism exhausts this host's RAM.
      ninjaFlags = (old.ninjaFlags or [ ]) ++ [ "-j4" ];
    }))
  ];

  my = {
    android.enable = true;
    audio.enable = true;
    bluetooth.enable = true;
    desktop.enable = true;
    impermanence.enable = true;
    libvirt.enable = true;
    nvidia.enable = true;
    podman.enable = true;
    printing.enable = true;
    sdr.enable = true;
    steam.enable = true;
    wireguard.enable = true;
  };

  # Set to the NixOS release at install time, then never change it
  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "26.05";
}
