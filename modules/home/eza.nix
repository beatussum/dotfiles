{ dotfiles-lib, ... }:
{
  flake.homeModules.eza =
    let
      module = {
        programs.eza = {
          enable = true;
          enableNushellIntegration = false;
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "eza";
    };
}
