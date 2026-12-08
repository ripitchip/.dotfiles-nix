# Laptop home overlay (see home/thomas.nix). Only applied when the system runs
# my.laptop (modules/nixos/laptop.nix), which on this repo means the ROG Flow.
{
  lib,
  osConfig,
  ...
}:
{
  # Terminal music players next to the niri session, which cannot show
  # player windows. They need audio: on a box without my.audio the
  # hypothetical "laptop without sound" keeps them off.
  my = lib.mkIf (osConfig.my.laptop.enable && osConfig.my.audio.enable) {
    ratune.enable = lib.mkForce true;
    subtui.enable = lib.mkForce true;
    termsonic.enable = lib.mkForce true;
  };
}
