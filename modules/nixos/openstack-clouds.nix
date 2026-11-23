# openstack-lab admin clouds.yaml (ctrl00's kolla-ansible post-deploy
# output, see ~/projects/openstack_ansible/openstack-lab/kolla) - only the
# admin password is secret (secrets/secrets.yaml: openstack.admin_password,
# shared by all 4 clouds below), the rest is static output, templated here
# so changing anything but the password never needs reopening sops.
{ config, lib, ... }:
let
  user = config.my.user.name;
  home = "${config.my.impermanence.persistPath}/home/${user}";
  pw = config.sops.placeholder."openstack/admin_password";
in
{
  options.my.openstackClouds.enable = lib.mkEnableOption "openstack-lab admin clouds.yaml at ~/.config/openstack/clouds.yaml";

  config = lib.mkIf config.my.openstackClouds.enable {
    sops.secrets."openstack/admin_password" = { };

    sops.templates."openstack-clouds-yaml" = {
      owner = user;
      mode = "0600";
      path = "${home}/.config/openstack/clouds.yaml";
      content = ''
        clouds:
          kolla-admin:
            auth:
              auth_url: http://10.0.50.9:5000
              project_domain_name: Default
              user_domain_name: Default
              project_name: admin
              username: admin
              password: ${pw}
            region_name: RegionOne
          kolla-admin-system:
            auth:
              auth_url: http://10.0.50.9:5000
              user_domain_name: Default
              system_scope: all
              username: admin
              password: ${pw}
            region_name: RegionOne
          kolla-admin-internal:
            auth:
              auth_url: http://10.0.50.9:5000
              project_domain_name: Default
              user_domain_name: Default
              project_name: admin
              username: admin
              password: ${pw}
            interface: internal
            region_name: RegionOne
          kolla-admin-system-internal:
            auth:
              auth_url: http://10.0.50.9:5000
              user_domain_name: Default
              system_scope: all
              username: admin
              password: ${pw}
            interface: internal
            region_name: RegionOne
      '';
    };
  };
}
