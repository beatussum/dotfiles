{ dotfiles-lib, ... }:
{
  flake.homeModules.l10n =
    let
      module = {
        home.keyboard = {
          layout = "fr,fr";
          model = "pc104";

          options = [
            "grp:shift_caps_toggle"
            "nbsp:level3"
          ];

          variant = "azerty,bepo";
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "localization support";
      option = "l10n";
    };
}
