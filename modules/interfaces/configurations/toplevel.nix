{
  config,
  inputs,
  lib,
  self,
  ...
}:
{
  options = {
    flake.configurations.toplevel = lib.mkOption {
      default = { };
      description = "Toplevel declarations";

      example = lib.literalExpression ''
        {
          flake.configurations.toplevel.asterix = {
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
              enableDisko = lib.mkEnableOption "disko";

              system = lib.mkOption {
                description = "The underlying system of the NixOS configuration";
                example = lib.literalExpression "\"x86_64-linux\"";
                type = lib.types.str;
              };

              toplevel = lib.mkOption {
                description = "The top level NixOS module of the configuration";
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
                                description = "Home Manage options for this user";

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
                        description = "The status of users of a given toplevel configuration";
                      };

                      areValidUsers =
                        let
                          isValidUser =
                            { name, value }:
                            let
                              exists = value.enable -> config.flake.users ? "${name}";
                              isHomeCoherent = value.home.enable -> config.flake.users."${name}".home != null;
                            in
                            exists && isHomeCoherent;
                        in
                        users: users |> lib.attrsToList |> builtins.all isValidUser;
                    in
                    lib.types.addCheck (default // override) areValidUsers;
                in
                lib.mkOption {
                  description = "Users used by the configuration";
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

  config = {
    flake.configurations = {
      home =
        let
          intoHomeConfigurations =
            toplevel:
            { system, users, ... }:
            users
            |> lib.filterAttrs (user: { enable, home, ... }: enable && home.enable)
            |> builtins.mapAttrs (
              user: value: {
                pkgs = inputs.nixpkgs.legacyPackages."${system}";
                modules = [ config.flake.users."${user}".home ] ++ builtins.attrValues self.homeModules;
              }
            );
        in
        config.flake.configurations.toplevel |> lib.concatMapAttrs intoHomeConfigurations;

      nixos =
        let
          intoNixosConfiguration =
            name:
            {
              enableDisko,
              system,
              toplevel,
              users,
              ...
            }:
            let
              diskoModules =
                if enableDisko then
                  [
                    inputs.disko.nixosModules.default
                    self.diskoConfigurations."${name}"
                  ]
                else
                  [ ];

              enabledUsers = users |> lib.filterAttrs (user: { enable, ... }: enable);

              hasHomeManagerUsers =
                enabledUsers |> builtins.attrValues |> builtins.any ({ home, ... }: home.enable);

              userModules =
                let
                  intoNixosModules =
                    user:
                    { home, ... }:
                    let
                      homeManagerModule = {
                        home-manager.users."${user}" = {
                          imports = config.flake.configurations.home."${user}".modules;
                        };
                      };
                    in
                    [ config.flake.users."${user}".nixos ]
                    ++ lib.optional (home.enable && home.asNixosModule) homeManagerModule;
                in
                enabledUsers
                |> builtins.mapAttrs intoNixosModules
                |> builtins.attrValues
                |> lib.flatten;
            in
            {
              inherit system;

              modules = [
                toplevel
              ]
              ++ diskoModules
              ++ userModules
              ++ builtins.attrValues self.nixosModules
              ++ lib.optional hasHomeManagerUsers inputs.home-manager.nixosModules.default;
            };
        in
        config.flake.configurations.toplevel |> builtins.mapAttrs intoNixosConfiguration;
    };
  };
}
