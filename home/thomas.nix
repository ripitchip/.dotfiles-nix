# Thomas's home: picks which modules/home features are on.
# home.username / home.homeDirectory are set by the NixOS home-manager module.
{
  config,
  osConfig,
  pkgs,
  ...
}:
{
  my = {
    shell.enable = true;
    aerc.enable = true;
    ansible.enable = osConfig.my.libvirt.enable;
    neovim.enable = true;
    zellij.enable = config.my.desktop.enable;
    kubernetes.enable = true;
    git = {
      enable = true;
      userName = "ripitchip";
      userEmail = osConfig.my.user.email;
    };
    # Follow the system: no niri session nor GUI apps on a machine without niri
    desktop.enable = osConfig.my.desktop.enable;
    firefox.enable = config.my.desktop.enable;
    screenshot.enable = config.my.desktop.enable;
    bitwarden.enable = config.my.desktop.enable;
    claude-code.enable = true;
    claude-desktop.enable = config.my.desktop.enable;
    protonmail.enable = config.my.desktop.enable;
    signal.enable = config.my.desktop.enable;
    sonora.enable = config.my.desktop.enable;
    nocturne.enable = config.my.desktop.enable;
    opencloud-desktop.enable = config.my.desktop.enable;
    proton-vpn.enable = config.my.desktop.enable;
    android-messages.enable = config.my.desktop.enable;
    nemo.enable = config.my.desktop.enable;
    obs.enable = config.my.desktop.enable;
    element.enable = config.my.desktop.enable;
    jan.enable = config.my.desktop.enable;
    sdrpp.enable = osConfig.my.sdr.enable;
    ratune.enable = osConfig.my.audio.enable;
    subtui.enable = osConfig.my.audio.enable;
    termsonic.enable = osConfig.my.audio.enable;
    vscode.enable = config.my.desktop.enable;
    zen-browser.enable = config.my.desktop.enable;
    helium.enable = config.my.desktop.enable;
    jellyfin.enable = config.my.desktop.enable;
    libreoffice.enable = config.my.desktop.enable;
    okular.enable = config.my.desktop.enable;
    minecraft.enable = config.my.desktop.enable;
    android-studio.enable = config.my.desktop.enable;
    flutter.enable = config.my.desktop.enable;
    vdirsyncer.enable = true;
  };

  # node00, node01: see my.secrets.sshKeys
  programs.ssh.settings."node00" = {
    HostName = "10.0.50.20";
    User = "administrator";
    IdentityFile = "~/.ssh/id_rsa";
    IdentitiesOnly = true;
  };
  programs.ssh.settings."node01" = {
    HostName = "10.0.50.21";
    User = "administrator";
    IdentityFile = "~/.ssh/id_rsa";
    IdentitiesOnly = true;
  };
  programs.ssh.settings."ctrl00" = {
    HostName = "10.0.50.10";
    User = "administrator";
    IdentityFile = "~/.ssh/id_rsa";
    IdentitiesOnly = true;
  };

  # Password in the oo7 keyring, unlocked at login:
  #   oo7-cli store 'SFR mail' service=mail account=sfr
  accounts.email.accounts.sfr = {
    primary = true;
    address = "thomasderudder@sfr.fr";
    userName = "thomasderudder@sfr.fr";
    realName = osConfig.my.user.fullName;
    imap = {
      host = "imap.sfr.fr";
      port = 993;
    };
    smtp = {
      host = "smtp.sfr.fr";
      port = 465;
    };
    passwordCommand = [
      "oo7-cli"
      "lookup"
      "--secret-only"
      "service=mail"
      "account=sfr"
    ];
    aerc.enable = config.my.aerc.enable;
  };

  home.packages = with pkgs; [
    fastfetch
    openssl
    openstackclient # `openstack` CLI, see my.openstackClouds.enable (clouds.yaml)
    kind       # Cluster API management cluster - run here, not in the openstack-lab
    clusterctl # devcontainer: its nested Docker-in-Docker has no working NAT/DNS
               # for bridge-networked containers (iptables disabled - see its
               # Dockerfile), which kind needs and kolla-build (network_mode=host)
               # doesn't. The host's own Docker already works fine for this.
    jq
    p7zip # 7z
    python3
    ripgrep
    tree
    unrar
    unzip
    usbimager
    yq-go # yq, see https://github.com/mikefarah/yq

    # DNS / network troubleshooting
    dnsutils # dig, nslookup, host
    whois
    mtr
    traceroute
    nmap
    bind # named-checkconf, rndc, ...
  ];

  programs.home-manager.enable = true;

  xdg = {
    enable = true;
    # Match the lowercase directories persisted in modules/nixos/impermanence.nix
    userDirs = {
      enable = true;
      createDirectories = true;
      desktop = "${config.home.homeDirectory}/desktop";
      documents = "${config.home.homeDirectory}/documents";
      download = "${config.home.homeDirectory}/downloads";
      music = "${config.home.homeDirectory}/music";
      pictures = "${config.home.homeDirectory}/pictures";
      videos = "${config.home.homeDirectory}/videos";
      templates = null;
      publicShare = null;
    };
  };

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "26.05";
}
