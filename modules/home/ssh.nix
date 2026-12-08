# Host entries of ~/.ssh/config, on every host (github.com included, so git
# pushes work anywhere). Keys come from my.secrets.sshKeys
# (modules/nixos/secrets.nix), so node00/node01/ctrl00 resolve on any machine
# with the task cluster network, not just here.
#
# hosts/<host>/home.nix can add more entries under programs.ssh.settings, but
# must also set programs.ssh.enable = true and its own enableDefaultConfig:
# it replaces this module's `config` block instead of merging with it.
{ ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings = {
      # Key from secrets/secrets.yaml, see my.secrets.sshKeys
      "github.com" = {
        User = "git";
        IdentityFile = "~/.ssh/id_rsa";
        IdentitiesOnly = true;
      };
      node00 = {
        HostName = "10.0.50.20";
        User = "administrator";
        IdentityFile = "~/.ssh/id_rsa";
        IdentitiesOnly = true;
      };
      node01 = {
        HostName = "10.0.50.21";
        User = "administrator";
        IdentityFile = "~/.ssh/id_rsa";
        IdentitiesOnly = true;
      };
      ctrl00 = {
        HostName = "10.0.50.10";
        User = "administrator";
        IdentityFile = "~/.ssh/id_rsa";
        IdentitiesOnly = true;
      };
    };
  };
}
