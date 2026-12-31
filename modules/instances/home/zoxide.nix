{ dotfiles-lib, ... }:
{
  flake.homeModules.zoxide =
    let
      module = {
        programs.zoxide = {
          enable = true;
          options = [ "--cmd cd" ];
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "zoxide";
    };
}
