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
      description = "NixOS configuration declarations";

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
          submodule = lib.types.submodule {
            options = {
              inherit (dotfiles-lib.options) system;

              modules = lib.mkOption {
                description = "The input modules used by the NixOS configuration";
                example = lib.literalExpression "[ ]";
                type = lib.types.listOf lib.types.deferredModule;
              };
            };
          };
        in
        lib.types.attrsOf submodule;
    };
  };

  config = {
    flake.nixosConfigurations =
      config.configurations.nixos
      |> builtins.mapAttrs (name: value: inputs.nixpkgs.lib.nixosSystem value);
  };
}
