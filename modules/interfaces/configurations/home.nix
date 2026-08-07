{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (inputs) home-manager;
in
{
  imports = [ home-manager.flakeModules.default ];

  options = {
    flake.configurations.home = lib.mkOption {
      default = { };
      description = "Home Manager configuration declarations";

      example = lib.literalExpression ''
        {
          flake.configurations.home.matteo = {
            pkgs = inputs.nixpkgs.legacyPackages."x86_64-linux";
            modules = [ ];
          };
        }
      '';

      type =
        let
          submodule = lib.types.submodule {
            options = {
              pkgs = lib.mkOption {
                description = "The `pkgs` instance used by Home Manager";
                example = lib.literalExpression "inputs.nixpkgs.legacyPackages.\"x86_64-linux\"";
                type = lib.types.pkgs;
              };

              modules = lib.mkOption {
                description = "The input modules used by the Home Manager configuration";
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
    flake.homeConfigurations =
      config.flake.configurations.home
      |> builtins.mapAttrs (name: value: home-manager.lib.homeManagerConfiguration value);
  };
}
