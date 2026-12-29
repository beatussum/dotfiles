{ dotfiles-lib, inputs, ... }:
{
  flake.homeModules.stylix =
    let
      module =
        { pkgs, ... }:
        {
          stylix = {
            enable = true;
            base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";
            polarity = "dark";

            targets = {
              gnome.enable = false;
              kde.enable = false;
              river.enable = false;
            };
          };
        };
    in
    dotfiles-lib.mkEnableModule {
      imports = [ inputs.stylix.homeModules.stylix ];
      inherit module;
      name = "Stylix";
    };
}
