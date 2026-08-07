{ dotfiles-lib, ... }:
{
  flake.nixosModules.htop =
    let
      module = {
        programs.htop = {
          enable = true;

          settings = {
          };
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "htop";
    };
}
