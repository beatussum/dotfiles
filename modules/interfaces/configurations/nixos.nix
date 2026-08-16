{
  config,
  dotfiles-lib,
  inputs,
  lib,
  ...
}:
{
  options = {
    configurations.nixos = lib.mkOption {
      default = { };
      description = "NixOS configuration declarations.";

      example = lib.literalExpression ''
        {
          configurations.nixos.asterix = {
            system = "x86_64-linux";
            modules = [ ];
          };
        }
      '';

      type =
        let
          configurationSubmodule = { config, lib, ... }: {
            options = {
              inherit (dotfiles-lib.options) system;

              modules = lib.mkOption {
                description = "The input modules used by the NixOS configuration.";
                example = lib.literalExpression "[ ]";
                type = with lib.types; listOf deferredModule;
              };

              configuration = lib.mkOption {
                description = "The configuration forwarded to `flake.nixosConfigurations`.";
                example = lib.literalExpression "{ }";
                internal = true;
                type = lib.types.raw;
              };
            };

            config = {
              configuration = inputs.nixpkgs.lib.nixosSystem { inherit (config) modules system; };
            };
          };
        in
        with lib.types;
        attrsOf (submodule configurationSubmodule);
    };
  };

  config = {
    flake.nixosConfigurations =
      config.configurations.nixos |> builtins.mapAttrs (_: { configuration, ... }: configuration);
  };
}
