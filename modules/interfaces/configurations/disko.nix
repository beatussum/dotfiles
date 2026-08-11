{
  config,
  inputs,
  lib,
  ...
}:
{
  imports = [ inputs.disko.flakeModule ];

  options = {
    configurations.disko = lib.mkOption {
      default = { };
      description = "disko configuration declarations.";
      type = lib.types.attrsOf lib.types.raw;

      apply =
        configurations: configurations |> builtins.mapAttrs (_: devices: { disko = { inherit devices; }; });

      example = lib.literalExpression ''
        {
          configurations.disko.foo = {
            disk.main = { /* disk description */  };
          };
        }
      '';
    };
  };

  config = {
    flake.diskoConfigurations = config.configurations.disko;
  };
}
