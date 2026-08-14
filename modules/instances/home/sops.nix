{ inputs, ... }:
{
  flake.homeModules.sops =
    {
      config,
      lib,
      options,
      ...
    }:
    {
      imports = [ inputs.sops-nix.homeManagerModules.default ];

      options = {
        modules.sops = lib.mkOption {
          default = { };
          description = "Manage the sops module.";
          example = lib.literalExpression "{ modules.sops.enable = true; }";

          type = lib.types.submodule {
            options = {
              enable = lib.mkEnableOption "sops";
              inherit (options.sops) defaultSopsFile secrets;
            };
          };
        };
      };

      config = lib.mkIf config.modules.sops.enable {
        sops = {
          inherit (config.modules.sops) defaultSopsFile secrets;

          age = {
            generateKey = true;
            keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
          };
        };
      };
    };
}
