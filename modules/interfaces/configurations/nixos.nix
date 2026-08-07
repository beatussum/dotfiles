{
  config,
  inputs,
  lib,
  ...
}:
{
  options = {
    flake.configurations.nixos = lib.mkOption {
      default = { };
      description = "NixOS configuration declarations";

      example = lib.literalExpression ''
        {
          flake.configurations.nixos.asterix = {
            system = "x86_64-linux";
            modules = [ ];
          };
        }
      '';

      type =
        let
          submodule = lib.types.submodule {
            options = {
              system = lib.mkOption {
                description = "The underlying system of the NixOS configuration";
                example = lib.literalExpression "\"x86_64-linux\"";
                type = lib.types.str;
              };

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
      config.flake.configurations.nixos
      |> builtins.mapAttrs (name: value: inputs.nixpkgs.lib.nixosSystem value);
  };
}
