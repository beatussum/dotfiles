{ dotfiles-lib, ... }:
{
  flake.nixosModules.l10n =
    let
      module = {
        console.keyMap = "fr";
        i18n.defaultLocale = "fr_FR.UTF-8";
        time.timeZone = "Europe/Paris";

        services.xserver.xkb = {
          layout = "fr,fr";
          model = "pc104";
          options = "grp:shift_caps_toggle,nbsp:level3";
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
