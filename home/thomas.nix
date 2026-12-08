# Thomas's home: the shared profile, plus a per-host overlay in
# hosts/<host>/home.nix (small files: one host file, one extra host).
# home.username / home.homeDirectory are set by the NixOS home-manager module.
{
  imports = [
    ./common.nix
    # Machine-specific my.*.enable overrides (lib.mkForce to disable),
    # extra programs.*, session variables, ... All hosts import this file,
    # so keep each overlay inside a `lib.mkIf` when it is not universal.
    ../hosts/laptop/home.nix
    ../hosts/desktop/home.nix
  ];
}
