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
                            base = "base";
                            settings.device = "/dev/nvme0n1";
                          };
                        }
                      '';

                      type = lib.types.submodule {
                        options = {
                          enable = lib.mkEnableOption "disko";
                          inherit (dotfiles-lib.options.disko) settings;

                          base = lib.mkOption {
                            description = "The disko configuration the export is based on.";
                            example = lib.literalExpression "\"base\"";
                            type = lib.types.str;
                          };
                        };
                      };
                    };

                    installer = lib.mkOption {
                      default = true;
                      description = "Generate a NixOS installer allowing to install this configuration.";
                      example = lib.literalExpression "false";
                      type = lib.types.bool;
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

  config =
    let
      installerName = host: "${host}-installer";
    in
    {
      configurations.nixos =
        let
          intoConfigurations =
            host:
            {
              disko,
              installer,
              settings,
              system,
              toplevel,
              users,
              ...
            }:
            let
              enabledUsers = users |> lib.filterAttrs (_: { enable, ... }: enable);

              mkConfiguration =
                let
                  baseConfiguration =
                    let
                      configuration =
                        let
                          diskoModules = lib.optionals disko.enable [
                            inputs.disko.nixosModules.default
                            config.configurations.disko."${host}"
                          ];

                          nixosUserModules =
                            enabledUsers |> builtins.attrNames |> builtins.map (user: config.users."${user}".nixos.nixosModule);
                        in
                        {
                          inherit system;

                          modules = [
                            config.hosts.base.base
                            toplevel

                            {
                              _module.args = { inherit settings; };
                              networking.hostName = host;
                            }
                          ]
                          ++ diskoModules
                          ++ nixosUserModules
                          ++ builtins.attrValues self.nixosModules;
                        };
                    in
                    configuration |> lib.toFunction |> lib.makeExtensible;
                in
                overlay:
                builtins.removeAttrs (baseConfiguration.extend (lib.toExtension overlay)) [
                  "__unfix__"
                  "extend"
                ];

              homeManagerModulesWithFilter =
                filter:
                let
                  homeManagerDefaultPackage = { pkgs, ... }: { environment.defaultPackages = [ pkgs.home-manager ]; };

                  modules =
                    let
                      intoHomeManagerModule = user: {
                        home-manager.users."${user}" = {
                          imports = config.configurations.home."${user}".modules;
                        };
                      };
                    in
                    enabledUsers
                    |> lib.filterAttrs (_: { home, ... }: home.enable && filter home)
                    |> builtins.attrNames
                    |> builtins.map intoHomeManagerModule;
                in
                modules
                ++ lib.optionals (modules != [ ]) [
                  inputs.home-manager.nixosModules.default
                  homeManagerDefaultPackage
                ];

              installerConfigurations =
                let
                  installedName = "${host}-installed";

                  installerToplevel =
                    {
                      lib,
                      modulesPath,
                      pkgs,
                      ...
                    }:
                    {
                      imports = [
                        "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix"
                      ]
                      ++ builtins.attrValues self.nixosModules;

                      _module.args = { inherit settings; };

                      environment.systemPackages =
                        let
                          installer = pkgs.writeShellScriptBin "install-${host}" ''
                            exec ${lib.getExe' pkgs.disko "disko-install"} \
                              --flake "${self}#${installedName}" \
                              "$@"
                          '';
                        in
                        [ installer ];

                      isoImage = {
                        edition = host;

                        storeContents =
                          let
                            h = config.configurations.nixos."${installedName}".configuration;

                            inputs =
                              let
                                dfs =
                                  visited: current:
                                  let
                                    children =
                                      let
                                        v = visited // {
                                          "${current.narHash}" = true;
                                        };
                                      in
                                      (current.inputs or { })
                                      |> builtins.attrValues
                                      |> builtins.filter (w: !(v."${w.narHash}" or false))
                                      |> builtins.map (w: dfs v w)
                                      |> lib.flatten;
                                  in
                                  [ current ] ++ children;
                              in
                              dfs { } self |> builtins.map ({ outPath, ... }: outPath);
                          in
                          [
                            h.config.system.build.toplevel
                            h.config.system.build.diskoScript
                            h.config.system.build.diskoScript.drvPath
                            h.pkgs.stdenv.drvPath
                            h.pkgs.base16-schemes

                            # https://github.com/NixOS/nixpkgs/blob/f2fd33a198a58c4f3d53213f01432e4d88474956/nixos/modules/system/activation/top-level.nix#L342
                            h.pkgs.perlPackages.ConfigIniFiles
                            h.pkgs.perlPackages.FileSlurp
                          ]
                          ++ inputs;
                      };

                      modules = {
                        l10n.enable = true;
                        nix.enable = true;
                      };
                    };
                in
                lib.optionalAttrs installer {
                  "${installedName}" =
                    let
                      addModules = prev: {
                        modules =
                          let
                            disableNetworkManager = { lib, ... }: { modules.networkmanager.enable = lib.mkVMOverride false; };

                            disableLanzabooteModule = { lib, ... }: {
                              boot.loader.systemd-boot.enable = lib.mkVMOverride true;
                              modules.lanzaboote.enable = lib.mkVMOverride false;
                            };

                            disablePasswordModule = { lib, ... }: {
                              users.users.matteo = {
                                initialPassword = "password";
                                hashedPasswordFile = lib.mkVMOverride null;
                              };
                            };

                            canTouchEfiVariables = { lib, ... }: {
                              boot.loader.efi.canTouchEfiVariables = lib.mkVMOverride true;
                            };

                            homeManagerModules =
                              let
                                default = homeManagerModulesWithFilter (_: true);

                                disabled = {
                                  home-manager.users.matteo = { lib, ... }: {
                                    modules = {
                                      anki.enable = lib.mkVMOverride false;
                                      librewolf.enable = lib.mkVMOverride false;
                                      rclone.enable = lib.mkVMOverride false;
                                    };
                                  };
                                };
                              in
                              default ++ [ disabled ];
                          in
                          prev.modules
                          ++ homeManagerModules
                          ++ [
                            canTouchEfiVariables
                            disableLanzabooteModule
                            disableNetworkManager
                            disablePasswordModule
                          ];
                      };
                    in
                    mkConfiguration addModules;

                  "${installerName host}" = {
                    inherit system;
                    modules = [ installerToplevel ];
                  };
                };

              mainConfiguration =
                let
                  addModules = prev: {
                    modules = prev.modules ++ homeManagerModulesWithFilter ({ asNixosModule, ... }: asNixosModule);
                  };
                in
                {
                  "${host}" = mkConfiguration addModules;
                };
            in
            lib.attrsets.unionOfDisjoint mainConfiguration installerConfigurations;
        in
        lib.concatMapAttrs intoConfigurations config.hosts.hosts;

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
            {
              "${base}".exports."${exported}" = lib.mkForce { inherit enable settings; };
            };
        in
        config.hosts.hosts
        |> builtins.mapAttrs (_: { disko, ... }: disko)
        |> lib.filterAttrs (_: { enable, ... }: enable)
        |> builtins.mapAttrs intoExported
        |> builtins.attrValues
        |> lib.mkMerge;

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

      perSystem = { system, ... }: {
        packages =
          let
            intoIsoImage =
              host: _:
              let
                inherit (config.configurations.nixos."${installerName host}".configuration.config.system.build)
                  isoImage
                  ;
              in
              lib.nameValuePair isoImage.isoName isoImage;
          in
          config.hosts.hosts
          |> lib.filterAttrs (_: value@{ installer, ... }: installer && value.system == system)
          |> lib.mapAttrs' intoIsoImage;
      };
    };
}
