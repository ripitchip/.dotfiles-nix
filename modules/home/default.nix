# home-manager modules, all off by default; enabled per user in home/<user>.nix
# or, per machine, in hosts/<host>/home.nix.
# Feature modules own everything they need: packages, config, persisted state.
#
# Always-on modules (configured but not `my.*.enable`d): packages.nix, ssh.nix,
# kind.nix, openstack.nix, impermanence.nix.
{
  imports = [
    ./android-messages.nix
    ./android-studio.nix
    ./ansible.nix
    ./bitwarden.nix
    ./claude-code.nix
    ./claude-desktop.nix
    ./codex.nix
    ./contacts
    ./desktop
    ./discord.nix
    ./drawio.nix
    ./element.nix
    ./firefox.nix
    ./flutter.nix
    ./gimp.nix
    ./git
    ./helium.nix
    ./impermanence.nix
    ./inkscape.nix
    ./jan.nix
    ./jellyfin.nix
    ./kind.nix
    ./kubernetes.nix
    ./learnharness.nix
    ./libreoffice.nix
    ./mail
    ./minecraft.nix
    ./neovim.nix
    ./nemo.nix
    ./nocturne.nix
    ./obs.nix
    ./okular.nix
    ./opencloud-desktop.nix
    ./openstack.nix
    ./packages.nix
    ./pi.nix
    ./proton-vpn.nix
    ./ratune.nix
    ./screenshot.nix
    ./sdrpp.nix
    ./shell.nix
    ./signal.nix
    ./solomd.nix
    ./sonora.nix
    ./ssh.nix
    ./subtui.nix
    ./termsonic.nix
    ./vault.nix
    ./vscode.nix
    ./vscodium.nix
    ./zen-browser.nix
    ./zellij.nix
  ];
}
