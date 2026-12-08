{ lib, ... }:
{
  options.my.aerc.enable = lib.mkEnableOption "aerc, a mail client in the terminal";

  # The aerc itself (programs.aerc + filters) lives in mail/default.nix, together
  # with the accounts: one place to read when the mail client misbehaves.
}
