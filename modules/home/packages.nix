# Every host: the tools that go on any machine, whatever its features.
# Feature-specific CLIs belong to their module (kubernetes.nix, openstack.nix,
# ...), not here.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    fastfetch
    jq
    openssl
    opencode # AI coding agent CLI, see https://opencode.ai
    p7zip # 7z
    pi-coding-agent # Pi, agentic coding CLI, see https://pi.dev
    python3
    ripgrep
    tree
    unrar
    unzip
    usbimager
    yq-go # yq, see https://github.com/mikefarah/yq

    # DNS / network troubleshooting
    dnsutils # dig, nslookup, host
    mtr
    nmap
    traceroute
    whois
    bind # named-checkconf, rndc, ...
  ];
}
