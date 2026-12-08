# Home-manager profile every host shares: options that hold whatever the
# system allows (niri session, SDR, audio), plus the always-on tools.
# Machine-specific additions (CLI audio players on a niri box, ...) go in
# hosts/<host>/home.nix.
{
  osConfig,
  ...
}:
let
  # The system's niri, not config.my.desktop.enable: reading the option here
  # while also defining it below makes it depend on itself (recursion).
  niri = osConfig.my.desktop.enable;
in
{
  imports = [
    ../modules/home/home.nix
  ];

  my = {
    # Always on: a login shell and a text editor everywhere.
    shell.enable = true;
    neovim.enable = true;
    git = {
      enable = true;
      userName = "ripitchip";
      userEmail = osConfig.my.user.email;
    };
    aerc.enable = true;
    protonmail.enable = niri;
    vdirsyncer.enable = true;

    # Kubernetes / OpenStack: the tools live in kind.nix, openstack.nix and
    # kubernetes.nix; ansible only makes sense next to the libvirt VMs.
    kubernetes.enable = true;
    ansible.enable = osConfig.my.libvirt.enable;
    vault.enable = true;

    claude-code.enable = true;
    pi.enable = true;
    codex.enable = true;

    # Follow the system: no niri session nor GUI apps on a machine without niri
    desktop.enable = niri;
    zellij.enable = niri;
    firefox.enable = niri;
    screenshot.enable = niri;
    bitwarden.enable = niri;
    claude-desktop.enable = niri;
    codex.desktop.enable = niri;
    signal.enable = niri;
    solomd.enable = niri;
    sonora.enable = niri;
    nocturne.enable = niri;
    opencloud-desktop.enable = niri;
    proton-vpn.enable = niri;
    android-messages.enable = niri;
    nemo.enable = niri;
    obs.enable = niri;
    element.enable = niri;
    discord.enable = niri;
    jan.enable = niri;
    learnharness.enable = niri;
    vscode.enable = niri;
    vscodium.enable = niri;
    zen-browser.enable = niri;
    helium.enable = niri;
    jellyfin.enable = niri;
    libreoffice.enable = niri;
    okular.enable = niri;
    minecraft.enable = niri;
    android-studio.enable = niri;
    flutter.enable = niri;
    gimp.enable = niri;
    inkscape.enable = niri;
    drawio.enable = niri;

    sdrpp.enable = osConfig.my.sdr.enable;

    # Terminal music players: they only need the sound system, not niri, so
    # they follow my.audio (a niri-less box can play music with ncmpcpp/mpv).
    # On a niri box, enable them in hosts/<host>/home.nix.
    ratune.enable = osConfig.my.audio.enable;
    subtui.enable = osConfig.my.audio.enable;
    termsonic.enable = osConfig.my.audio.enable;
  };
}
