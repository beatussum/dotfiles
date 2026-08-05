{ dotfiles-lib, ... }:
{
  flake.homeModules.keepassxc =
    let
      module = {
        programs.keepassxc = {
          autostart = true;
          enable = true;
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "KeePassXC";
      option = "keepassxc";
    };
}
