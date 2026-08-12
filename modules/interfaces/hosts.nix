{
  config,
  dotfiles-lib,
  inputs,
  lib,
  self,
  ...
}:
{
  options = {
    hosts = lib.mkOption {
      default = { };
      description = "Host declarations.";

      example = lib.literalExpression ''
        {
          hosts.hosts.asterix = {
            system = "x86_64-linux";
            toplevel = { };

            users.matteo = {
              enable = true;

              home = {
                enable = true;
                asNixosModule = true;
              };
            };
          };
        }
      '';

      type = lib.types.submodule {
        options = {
          base = lib.mkOption {
            default = { };
            description = "The base module for all host declarations.";
            example = lib.literalExpression "{ }";

            type = lib.types.submodule {
              options = {
                inherit (dotfiles-lib.options) settings;

                base = lib.mkOption {
                  default = { };
                  description = "The base module for all host declarations.";
                  example = lib.literalExpression "{ }";
                  type = lib.types.deferredModule;
                };
              };
            };
          };

          hosts = lib.mkOption {
            default = { };
            description = "Host declarations.";

            example = lib.literalExpression ''
              {
                hosts.asterix = {
                  system = "x86_64-linux";
                  toplevel = { };

                  users.matteo = {
                    enable = true;

                    home = {
                      enable = true;
                      asNixosModule = true;
                    };
                  };
                };
              }
            '';

            type =
              let
                configurationType = lib.types.submodule {
                  options = {
                    inherit (dotfiles-lib.options) system;

                    disko = lib.mkOption {
                      default = { };
                      description = "The status of the disko configuration the host one is using.";

                      example = lib.literalExpression ''
                        {
                          disko = {
                            enable = true;

                            exports.asterix = {
                              enable = true;
                              base = "base";
                              settings.device = "/dev/nvme0n1";
                            };
                          };
                        }
                      '';

                      type = lib.types.submodule {
                        options = {
                          enable = lib.mkEnableOption "disko";

                          exports = lib.mkOption {
                            default = { };
                            description = "Exported disko configuration declarations.";

                            example = lib.literalExpression ''
                              {
                                exports.asterix = {
                                  enable = true;
                                  base = "base";
                                  settings.device = "/dev/nvme0n1";
                                };
                              }
                            '';

                            type =
                              let
                                diskoType = lib.types.submodule {
                                  options = {
                                    enable = lib.mkEnableOption "the disko configuration";
                                    inherit (dotfiles-lib.options.disko) settings;

                                    base = lib.mkOption {
                                      description = "The disko configuration the export is based on.";
                                      example = lib.literalExpression "\"base\"";
                                      type = lib.types.str;
                                    };
                                  };
                                };
                              in
                              lib.types.attrsOf diskoType;
                          };
                        };
                      };
                    };

                    settings = dotfiles-lib.options.settings // {
                      apply = s: config.hosts.base.settings // s;
                    };

                    toplevel = lib.mkOption {
                      description = "The top level NixOS module of the configuration.";
                      example = lib.literalExpression "{ }";
                      type = lib.types.deferredModule;
                    };

                    users =
                      let
                        type =
                          let
                            default =
                              let
                                userType = lib.types.submodule {
                                  options = {
                                    enable = lib.mkEnableOption "this user";

                                    home = lib.mkOption {
                                      description = "Home Manage options for this user.";

                                      example = lib.literalExpression ''
                                        {
                                          home = {
                                            enable = true;
                                            asNixosModule = true;
                                          };
                                        }
                                      '';

                                      type = lib.types.submodule {
                                        options = {
                                          enable = lib.mkEnableOption "the user's Home Manager module";
                                          asNixosModule = lib.mkEnableOption "the user's Home Manager module as a NixOS module";
                                        };
                                      };
                                    };
                                  };
                                };
                              in
                              lib.types.attrsOf userType;

                            override = {
                              name = "usersStatus";
                              description = "The status of users of a given toplevel configuration.";
                            };

                            areValidUsers =
                              let
                                isValidUser =
                                  { name, value }:
                                  let
                                    exists = value.enable -> config.users ? "${name}";
                                    isHomeCoherent = value.home.enable -> config.users."${name}".home != null;
                                  in
                                  exists && isHomeCoherent;
                              in
                              users: users |> lib.attrsToList |> builtins.all isValidUser;
                          in
                          lib.types.addCheck (default // override) areValidUsers;
                      in
                      lib.mkOption {
                        description = "Users used by the configuration.";
                        inherit type;

                        example = lib.literalExpression ''
                          {
                            users.matteo = {
                              enable = true;

                              home = {
                                enable = true;
                                asNixosModule = true;
                              };
                            };
                          }
                        '';
                      };
                  };
                };
              in
              lib.types.attrsOf configurationType;
          };
        };
      };
    };
  };

  config = {
    configurations = {
      nixos =
        let
          intoNixosConfiguration =
            {
              disko,
              settings,
              system,
              toplevel,
              users,
              ...
            }:
            let
              diskoModules =
                let
                  diskoConfigurations =
                    disko.exports
                    |> builtins.mapAttrs (exported: _: config.configurations.disko."${exported}")
                    |> builtins.attrValues;
                in
                lib.optionals disko.enable ([ inputs.disko.nixosModules.default ] ++ diskoConfigurations);

              enabledUsers = users |> lib.filterAttrs (_: { enable, ... }: enable);

              homeManagerModules =
                let
                  intoHomeManagerModule = user: {
                    home-manager.users."${user}" = {
                      imports = config.configurations.home."${user}".modules;
                    };
                  };
                in
                enabledUsers
                |> lib.filterAttrs (_: { home, ... }: home.enable)
                |> builtins.attrNames
                |> builtins.map intoHomeManagerModule;

              nixosUserModules =
                enabledUsers |> builtins.attrNames |> builtins.map (user: config.users."${user}".nixos.nixosModule);
            in
            {
              inherit system;

              modules = [
                { _module.args = { inherit settings; }; }
                config.hosts.base.base
                toplevel
              ]
              ++ diskoModules
              ++ homeManagerModules
              ++ nixosUserModules
              ++ builtins.attrValues self.nixosModules
              ++ lib.optional (homeManagerModules != [ ]) inputs.home-manager.nixosModules.default;
            };
        in
        config.hosts.hosts |> builtins.mapAttrs (_: intoNixosConfiguration);
    };

    disko =
      let
        intoExported =
          exported:
          {
            enable,
            base,
            settings,
            ...
          }:
          let
            exports = {
              exports."${exported}" = lib.mkForce { inherit enable settings; };
            };
          in
          lib.nameValuePair base exports;
      in
      config.hosts.hosts
      |> builtins.mapAttrs (_: { disko, ... }: disko)
      |> lib.filterAttrs (_: { enable, ... }: enable)
      |> lib.concatMapAttrs (_: { exports, ... }: exports)
      |> lib.mapAttrs' intoExported;

    users =
      let
        intoUsers =
          {
            settings,
            system,
            users,
            ...
          }:
          users |> builtins.mapAttrs (_: value: value // { inherit settings system; });

        markAsExported = { settings, system, ... }: {
          home.exported = lib.mkForce {
            enable = true;
            inherit settings system;
          };
        };
      in
      config.hosts.hosts
      |> lib.concatMapAttrs (_: intoUsers)
      |> lib.filterAttrs (_: { enable, home, ... }: enable && home.enable)
      |> builtins.mapAttrs (_: markAsExported);
  };
}
