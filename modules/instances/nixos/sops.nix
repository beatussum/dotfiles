{ inputs, ... }:
{
  flake.nixosModules.sops =
    { config, lib, ... }:
    {
      imports = [ inputs.sops-nix.nixosModules.default ];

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
            };
          };
        };
      };

      config = lib.mkIf config.modules.sops.enable {
        sops = {
          inherit (config.modules.sops) defaultSopsFile;

          age.sshKeyPaths =
            config.services.openssh.hostKeys
            |> builtins.filter ({ type, ... }: type == "ed25519")
            |> builtins.map ({ path, ... }: path);
        };
      };
    };
}
