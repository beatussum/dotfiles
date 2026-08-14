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
    users = lib.mkOption {
      default = { };
      description = "User declarations.";

      example = lib.literalExpression ''
        {
          users.matteo = {
            home = { };
            nixos = { };
          };
        }
      '';

      type =
        let
          userSubmodule = { lib, name, ... }: {
            options = {
              home = lib.mkOption {
                description = "The top level Home Manager module.";
                example = lib.literalExpression "{ }";

                type = lib.types.submodule {
                  options = {
                    exported = lib.mkOption {
                      default = { };
                      description = "The exporting status of the top level Home Manager module.";

                      example = lib.literalExpression ''
                        {
                          exported = {
                            enable = true;
                            system = "x86_64-linux";
                          };
                        }
                      '';

                      type = lib.types.submodule {
                        options = {
                          enable = lib.mkEnableOption "exporting";
                          inherit (dotfiles-lib.options) settings system;
                        };
                      };
                    };

                    toplevel = lib.mkOption {
                      description = "The top level Home Manager module.";
                      example = lib.literalExpression "{ }";
                      type = lib.types.deferredModule;

                      apply =
                        module:
                        lib.mkMerge [
                          module

                          {
                            home = {
                              homeDirectory = "/home/${name}";
                              username = "${name}";
                            };
                          }
                        ];
                    };
                  };
                };
              };

              nixos = lib.mkOption {
                description = "The NixOS module defining the user.";
                example = lib.literalExpression "{ }";

                type =
                  let
                    nixosSubmodule = { config, lib, ... }: {
                      options = {
                        nixosModule = lib.mkOption {
                          description = "The output NixOS module.";
                          example = lib.literalExpression "{ }";
                          internal = true;
                          type = lib.types.deferredModule;
                        };

                        password = lib.mkOption {
                          default = { };
                          description = "Password management settings.";

                          example = lib.literalExpression ''
                            {
                              password = {
                                enable = true;
                                sopsFile = ./secrets.yaml;
                              };
                            }
                          '';

                          type = lib.types.submodule {
                            options = {
                              enable = lib.mkEnableOption "password management";

                              sopsFile = lib.mkOption {
                                description = "Sops file the password is loaded from.";
                                example = lib.literalExpression "./secrets.yaml";
                                type = lib.types.pathInStore;
                              };
                            };
                          };
                        };

                        toplevel = lib.mkOption {
                          description = "The NixOS module defining the user.";
                          example = lib.literalExpression "{ }";
                          type = lib.types.raw;

                          apply =
                            wrapped:
                            let
                              module = args: {
                                users.users."${name}" = w args;
                              };

                              w = lib.toFunction wrapped;
                            in
                            lib.mirrorFunctionArgs w module;
                        };
                      };

                      config = {
                        nixosModule =
                          let
                            passwordModule =
                              let
                                secret = "users/${name}/password_hash";
                                inherit (config.password) sopsFile;
                              in
                              { config, ... }: {
                                imports = [ inputs.sops-nix.nixosModules.default ];

                                sops.secrets."${secret}" = {
                                  neededForUsers = true;
                                  inherit sopsFile;
                                };

                                users.users."${name}".hashedPasswordFile = config.sops.secrets."${secret}".path;
                              };
                          in
                          lib.mkMerge [
                            config.toplevel
                            (lib.mkIf config.password.enable passwordModule)
                          ];
                      };
                    };
                  in
                  lib.types.submodule nixosSubmodule;
              };
            };
          };
        in
        with lib.types;
        attrsOf (submodule userSubmodule);
    };
  };

  config = {
    configurations.home =
      let
        intoHomeConfiguration =
          {
            exported,
            toplevel,
            ...
          }:
          {
            inherit (exported) system;
            modules = [
              { _module.args = { inherit (exported) settings; }; }
              toplevel
            ]
            ++ builtins.attrValues self.homeModules;
          };
      in
      config.users
      |> builtins.mapAttrs (_: { home, ... }: home)
      |> lib.filterAttrs (_: { exported, ... }: exported.enable)
      |> builtins.mapAttrs (_: intoHomeConfiguration);
  };
}
