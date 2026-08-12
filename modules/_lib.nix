{ lib }:
{
  mkEnableModule =
    {
      imports ? [ ],
      module,
      name,
      option ? lib.toLower name,
    }:
    let
      args =
        let
          moduleArgs = if isFunction then builtins.functionArgs module else { };
        in
        moduleArgs // (builtins.functionArgs ret);

      isFunction = builtins.isFunction module;

      ret =
        args@{ config, lib, ... }:
        {
          inherit imports;

          options = {
            modules."${option}" = lib.mkOption {
              default = { };
              description = "Manage the ${name} module";
              example = lib.literalExpression "modules.\"${option}\".enable = true;";

              type = lib.types.submodule {
                options = {
                  enable = lib.mkEnableOption name;
                };
              };
            };
          };

          config =
            let
              asRaw = if isFunction then module args else module;
            in
            lib.mkIf config.modules."${option}".enable asRaw;
        };
    in
    lib.setFunctionArgs ret args;

  options = {
    settings = lib.mkOption {
      default = { };
      description = "Common settings shared between Home Manager and NixOS configurations.";
      example = lib.literalExpression "{ foo = \"bar\"; }";
      type = lib.types.raw;
    };

    system = lib.mkOption {
      default = null;
      description = "The system the `pkgs` instance is using";
      example = lib.literalExpression "\"x86_64-linux\"";
      type = lib.types.nullOr (lib.types.enum lib.systems.doubles.all);
    };

    disko.settings = lib.mkOption {
      default = { };
      description = "The settings applied to the top level module";
      example = lib.literalExpression "{ device = \"/dev/sda\" }";
      type = lib.types.raw;
    };
  };
}
