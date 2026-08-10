{
  config,
  dotfiles-lib,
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
    configurations.home = lib.mkOption {
      default = { };
      description = "Home Manager configuration declarations";

      example = lib.literalExpression ''
        {
          configurations.home.matteo = {
            pkgs = inputs.nixpkgs.legacyPackages."x86_64-linux";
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
                description = "The input modules used by the Home Manager configuration";
                example = lib.literalExpression "[ ]";
                type = lib.types.listOf lib.types.deferredModule;
              };

              pkgs = lib.mkOption {
                default = if config.system != null then inputs.nixpkgs.legacyPackages."${config.system}" else null;
                description = "The `pkgs` instance used by Home Manager";
                example = lib.literalExpression "inputs.nixpkgs.legacyPackages.\"x86_64-linux\"";
                type = lib.types.pkgs;
              };
            };
          };
        in
        lib.types.attrsOf (lib.types.submodule configurationSubmodule);
    };
  };

  config = {
    flake.homeConfigurations =
      let
        intoHomeConfiguration =
          { modules, pkgs, ... }:
          home-manager.lib.homeManagerConfiguration {
            inherit modules;
            inherit pkgs;
          };
      in
      config.configurations.home |> builtins.mapAttrs (_: intoHomeConfiguration);
  };
}
