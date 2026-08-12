{ dotfiles-lib, ... }:
{
  flake.nixosModules.l10n =
    let
      module = { lib, settings, ... }: {
        console.keyMap = "fr";
        i18n.defaultLocale = "fr_FR.UTF-8";
        time.timeZone = "Europe/Paris";

        services.xserver.xkb = settings.keyboard // {
          options = lib.join "," settings.keyboard.options;
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "localization support";
      option = "l10n";
    };
}
