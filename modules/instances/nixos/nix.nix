{ dotfiles-lib, ... }:
{
  flake.nixosModules.nix =
    let
      module = {
        nix.settings = {
          use-xdg-base-directories = true;

          experimental-features = [
            "flakes"
            "nix-command"
            "pipe-operators"
          ];
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "Nix";
    };
}
