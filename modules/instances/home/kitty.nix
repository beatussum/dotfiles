{ dotfiles-lib, ... }:
{
  flake.homeModules.kitty =
    let
      module = {
        programs.kitty = {
          enable = true;
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "kitty";
    };
}
