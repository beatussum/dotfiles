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
              settings.device = "/dev/sda";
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
                      {
                        name,
                        config,
                        lib,
                        ...
                      }:
                      {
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
                          module =
                            let
                              settings = config.settings // {
                                inherit name;
                              };
                            in
                            lib.mkDefault ((lib.toFunction toplevel) settings);
                        };
                      };
                  in
                  with lib.types;
                  attrsOf (submodule exportSubmodule);
              };

              toplevel = lib.mkOption {
                description = "The disko configurable disko module.";
                example = lib.literalExpression "{ }";
                type = with lib.types; either (functionTo disko.lib.toplevel) disko.lib.toplevel;
              };
            };
          };
        in
        with lib.types;
        attrsOf (submodule configurationSubmodule);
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
