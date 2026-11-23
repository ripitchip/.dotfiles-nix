# Client tunnel into the home network, as a NetworkManager profile so it can
# be toggled with `nmcli connection up/down wg0` instead of always-on.
# Private key at secrets/secrets.yaml:wireguard.privatekey (see secrets.nix),
# injected via an environment file rendered by sops-nix, never in the Nix store.
{ config, lib, ... }:
{
  options.my.wireguard.enable = lib.mkEnableOption "WireGuard tunnel into the home network (nmcli-managed)";

  config = lib.mkIf config.my.wireguard.enable {
    sops.secrets."wireguard/privatekey" = { };
    sops.templates."wireguard-wg0-env".content = ''
      WG_PRIVATE_KEY=${config.sops.placeholder."wireguard/privatekey"}
    '';

    networking.networkmanager.ensureProfiles = {
      environmentFiles = [ config.sops.templates."wireguard-wg0-env".path ];

      profiles.wg0 = {
        connection = {
          id = "wg0";
          type = "wireguard";
          interface-name = "wg0";
          autoconnect = false;
        };

        wireguard = {
          private-key = "$WG_PRIVATE_KEY";
        };

        "wireguard-peer.C7B8L7cDu1qPs3IStpkxkwKIL5Ge8UaL58hOPZmm73Y=" = {
          endpoint = "82.67.180.32:51820";
          allowed-ips = "10.0.10.0/24;10.0.40.0/24;10.0.50.0/24;10.0.60.0/24;10.0.70.0/24;";
          persistent-keepalive = 25;
        };

        ipv4 = {
          method = "manual";
          address1 = "10.0.30.100/32";
          dns = "10.0.30.1;";
          # Lower than wifi's default metric (600): wins the route to the
          # AllowedIPs subnets even if wifi also hands out an overlapping one.
          route-metric = 50;
        };

        ipv6.method = "disabled";
      };
    };
  };
}
