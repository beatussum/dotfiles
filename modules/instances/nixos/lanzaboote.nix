{ inputs, ... }:
{
  flake.nixosModules.lanzaboote =
    { config, lib, ... }:
    {
      imports = [ inputs.lanzaboote.nixosModules.default ];

      options = {
        modules.lanzaboote = lib.mkOption {
          default = { };
          description = "Manage the Lanzaboote module.";
          example = lib.literalExpression "modules.lanzaboote.enable = true;";

          type = lib.types.submodule {
            options = {
              enable = lib.mkEnableOption "Lanzaboote";
            };
          };
        };
      };

      config =
        let
          inherit (config.modules.lanzaboote) enable;
        in
        lib.mkIf enable {
          boot = {
            lanzaboote = {
              enable = true;
              autoGenerateKeys.enable = true;
              autoEnrollKeys.enable = true;
              pkiBundle = "/var/lib/sbctl";

              settings = {
                auto-poweroff = true;
                default = "@saved";
              };
            };

            loader = {
              timeout = 15;

              systemd-boot = {
                enable = lib.mkForce false;
                editor = false;
              };
            };
          };
        };
    };
}
