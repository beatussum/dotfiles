{ dotfiles-lib, ... }:
{
  flake.homeModules.fastfetch =
    let
      module = {
        programs.fastfetch.enable = true;
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "Fastfetch";
    };
}
