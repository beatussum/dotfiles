{ dotfiles-lib, ... }:
{
  flake.nixosModules.hyprland =
    let
      module = {
        programs.hyprland = {
          enable = true;
          withUWSM = true;
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "Hyprland";
    };
}
