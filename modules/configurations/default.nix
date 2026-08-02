{
  config,
  inputs,
  lib,
  self,
  ...
}:
{
  options = {
    configurations = lib.mkOption {
      type = lib.types.submodule {
        options = {
          home = lib.mkOption {
            type = lib.types.lazyAttrsOf (
              lib.types.submodule {
                options = {
                  pkgs = lib.mkOption {
                    type = lib.types.pkgs;
                  };

                  module = lib.mkOption {
                    type = lib.types.deferredModule;
                  };
                };
              }
            );
          };

          nixos = lib.mkOption {
            type = lib.types.lazyAttrsOf (
              lib.types.submodule {
                options = {
                  system = lib.mkOption {
                    type = lib.types.str;
                  };

                  module = lib.mkOption {
                    type = lib.types.deferredModule;
                  };
                };
              }
            );
          };
        };
      };
    };
  };

  config = {
    flake =
      let
        mkIso =
          name: system:
          let
            installer =
              { lib, pkgs, ... }:
              let
                dfsInputs =
                  {
                    node,
                    visited ? { },
                  }:
                  let
                    key = node: "${builtins.unsafeDiscardStringContext node}";
                    inputs = lib.attrValues (node.inputs or { });

                    newVisited = visited // {
                      "${key node}" = true;
                    };
                  in
                  inputs
                  ++ builtins.concatMap (
                    input:
                    if visited ? "${key input}" then
                      [ ]
                    else
                      dfsInputs {
                        node = input;
                        visited = newVisited;
                      }
                  ) inputs;

                flakeOutPaths =
                  let
                    inputs = dfsInputs { node = self; };
                  in
                  builtins.map (input: input.outPath) inputs;

                script = pkgs.writeShellScriptBin "install-${name}" ''
                  exec "${pkgs.disko}/bin/disko-install" --flake "${self}#${name}" "''$@"
                '';

                dependencies = [
                  self.nixosConfigurations.${name}.config.system.build.toplevel
                  self.nixosConfigurations.${name}.config.system.build.diskoScript
                  self.nixosConfigurations.${name}.pkgs.stdenv

                  # https://github.com/NixOS/nixpkgs/blob/f2fd33a198a58c4f3d53213f01432e4d88474956/nixos/modules/system/activation/top-level.nix#L342
                  self.nixosConfigurations.${name}.pkgs.perlPackages.ConfigIniFiles
                  self.nixosConfigurations.${name}.pkgs.perlPackages.FileSlurp

                  (self.nixosConfigurations.${name}.pkgs.closureInfo { rootPaths = [ ]; })
                ]
                ++ flakeOutPaths;

                closureInfo = pkgs.closureInfo { rootPaths = dependencies; };
              in
              {
                environment.etc."install-closure".source = "${closureInfo}/store-paths";
                environment.systemPackages = [ script ];
              };

            iso = { config, modulesPath, ... }: {
              imports = [ "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix" ];

              isoImage = {
                edition = name;
                makeBiosBootable = false;
              };
            };

            configuration = inputs.nixpkgs.lib.nixosSystem {
              inherit system;

              modules = [
                installer
                iso
                self.nixosModules.l10n
              ];
            };
          in
          configuration;
      in
      {
        homeConfigurations = lib.mapAttrs (
          name:
          { pkgs, module }:
          inputs.home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            modules = [ module ];
          }
        ) config.configurations.home;

        nixosConfigurations = lib.concatMapAttrs (
          name:
          { system, module }:
          {
            "${name}" = inputs.nixpkgs.lib.nixosSystem {
              inherit system;
              modules = [ module ];
            };

            "${name}-installer" = mkIso name system;
          }
        ) config.configurations.nixos;
      };
  };
}
