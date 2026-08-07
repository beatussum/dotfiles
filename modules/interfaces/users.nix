{ lib, ... }:
{
  flake.options = {
    users = lib.mkOption {
      default = { };
      description = "User declarations";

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
                description = "The top level Home Manager module";
                example = lib.literalExpression "{ }";
                type = lib.types.deferredModule;
              };

              nixos = lib.mkOption {
                description = "The NixOS module defining the user";
                example = lib.literalExpression "{ }";
                type = lib.types.deferredModule;
              };
            };
          };
        in
        lib.types.attrsOf submodule;
    };
  };
}
