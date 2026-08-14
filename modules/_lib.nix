{ lib }:
let
  mkModule =
    {
      extraOptions,
      imports,
      module,
      name,
      option,
    }:
    let
      args = (builtins.functionArgs m) // (builtins.functionArgs ret);
      m = lib.toFunction module;

      ret =
        args@{ config, lib, ... }:
        {
          inherit imports;

          options = {
            modules."${option}" = lib.mkOption {
              default = { };
              description = "Manage the ${name} module.";
              example = lib.literalExpression "modules.\"${option}\".enable = true;";

              type = lib.types.submodule {
                options = {
                  enable = lib.mkEnableOption name;
                }
                // extraOptions;
              };
            };
          };

          config = lib.mkIf config.modules."${option}".enable (m args);
        };
    in
    lib.setFunctionArgs ret args;
in
{
  mkEnableModule =
    {
      imports ? [ ],
      module,
      name,
      option ? lib.toLower name,
    }:
    mkModule {
      extraOptions = { };

      inherit
        imports
        module
        name
        option
        ;
    };

  mkSecretModule =
    {
      imports ? [ ],
      module,
      name,
      option ? lib.toLower name,
      secrets,
    }:
    let
      extraOptions = {
        secrets =
          let
            type =
              let
                intoSecret =
                  key: args:
                  lib.mkOption {
                    example = lib.literalExpression "config.modules.sops.secrets.\"${key}\".path";
                    type = lib.types.str;
                  }
                  // args;
              in
              lib.types.submodule { options = builtins.mapAttrs intoSecret secrets; };
          in
          lib.mkOption {
            inherit type;

            description = ''
              Sensitive configuration values such as passwords, API keys, and tokens. These
              must be provided as file paths to the secrets, which will be read at activation
              time.
            '';

            example = lib.literalExpression ''
              {
                foo = config.modules.sops.secrets."foo".path;
                bar = config.modules.sops.secrets."bar".path;
              }
            '';
          };
      };
    in
    mkModule {
      inherit
        extraOptions
        imports
        module
        name
        option
        ;
    };

  options = {
    settings = lib.mkOption {
      default = { };
      description = "Common settings shared between Home Manager and NixOS configurations.";
      example = lib.literalExpression "{ foo = \"bar\"; }";
      type = lib.types.raw;
    };

    system = lib.mkOption {
      default = null;
      description = "The system the `pkgs` instance is using.";
      example = lib.literalExpression "\"x86_64-linux\"";
      type = with lib.types; nullOr (enum lib.systems.doubles.all);
    };

    disko.settings = lib.mkOption {
      default = { };
      description = "The settings applied to the top level module.";
      example = lib.literalExpression "{ device = \"/dev/sda\" }";
      type = lib.types.raw;
    };
  };
}
