{
  config,
  dotfiles-lib,
  inputs,
  lib,
  ...
}:
let
  inherit (inputs) disko;
in
{
  options = {
    disko = lib.mkOption {
      default = { };
      description = "disco helper for managing configurable declarations.";

      example = lib.literalExpression ''
        {
          disko.base = {
            toplevel = { device }: { /* disko device declarations */ };

            exports.base = {
              enable = true;
              device = "/dev/sda";
            };
          };
        }
      '';

      type =
        let
          configurationSubmodule = { config, lib, ... }: {
            options = {
              exports = lib.mkOption {
                default = { };
                description = "disco configuration exported in `discoConfigurations`.";

                example = lib.literalExpression ''
                  {
                    exports.foo = {
                      enable = true;
                      settings.device = "/dev/sda";
                    };
                  }
                '';

                type =
                  let
                    exportSubmodule =
                      let
                        inherit (config) toplevel;
                      in
                      { config, lib, ... }: {
                        options = {
                          enable = lib.mkEnableOption "exporting";
                          inherit (dotfiles-lib.options.disko) settings;

                          module = lib.mkOption {
                            defaultText = "The top level module with the given settings.";
                            description = "The exported module.";
                            internal = true;
                            type = disko.lib.toplevel;
                          };
                        };

                        config = {
                          module = lib.mkDefault ((lib.toFunction toplevel) config.settings);
                        };
                      };
                  in
                  lib.types.attrsOf (lib.types.submodule exportSubmodule);
              };

              toplevel = lib.mkOption {
                description = "The disko configurable disko module.";
                example = lib.literalExpression "{ }";
                type = lib.types.either (lib.types.functionTo disko.lib.toplevel) disko.lib.toplevel;
              };
            };
          };
        in
        lib.types.attrsOf (lib.types.submodule configurationSubmodule);
    };
  };

  config = {
    configurations.disko =
      config.disko
      |> lib.concatMapAttrs (_: { exports, ... }: exports)
      |> lib.filterAttrs (_: { enable, ... }: enable)
      |> builtins.mapAttrs (_: { module, ... }: module);
  };
}
