{
  config,
  dotfiles-lib,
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
          submodule = lib.types.submodule {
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
                          inherit (dotfiles-lib.options) system;
                        };
                      };
                    };

                    toplevel = lib.mkOption {
                      description = "The top level Home Manager module.";
                      example = lib.literalExpression "{ }";
                      type = lib.types.deferredModule;
                    };
                  };
                };
              };

              nixos = lib.mkOption {
                description = "The NixOS module defining the user.";
                example = lib.literalExpression "{ }";
                type = lib.types.deferredModule;
              };
            };
          };
        in
        lib.types.attrsOf submodule;
    };
  };

  config = {
    configurations.home =
      let
        intoHomeConfiguration = { exported, toplevel, ... }: {
          inherit (exported) system;
          modules = [ toplevel ] ++ builtins.attrValues self.homeModules;
        };
      in
      config.users
      |> builtins.mapAttrs (_: { home, ... }: home)
      |> lib.filterAttrs (_: { exported, ... }: exported.enable)
      |> builtins.mapAttrs (_: intoHomeConfiguration);
  };
}
