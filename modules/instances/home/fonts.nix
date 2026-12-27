{ dotfiles-lib, ... }:
{
  flake.homeModules.fonts =
    let
      module =
        { pkgs, ... }:
        {
          fonts.fontconfig.enable = true;

          home.packages = with pkgs.nerd-fonts; [
            dejavu-sans-mono
            fira-code
          ];
        };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "fonts";
    };
}
