{ inputs, ... }:
{
  flake.homeModules.sops =
    { config, lib, ... }:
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

              defaultSopsFile = lib.mkOption {
                description = "Default sops file used for all secrets.";
                example = lib.literalExpression "./secrets.yaml";
                type = lib.types.pathInStore;
              };

              secrets = lib.mkOption {
                default = [ ];
                description = "Secrets to decrypt.";
                type = with lib.types; listOf str;
              };
            };
          };
        };
      };

      config = lib.mkIf config.modules.sops.enable {
        sops = {
          age = {
            generateKey = true;
            keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
          };

          inherit (config.modules.sops) defaultSopsFile;

          secrets =
            let
              intoNameValue = name: {
                inherit name;
                value = { };
              };
            in
            config.modules.sops.secrets |> builtins.map intoNameValue |> builtins.listToAttrs;
        };
      };
    };
}
