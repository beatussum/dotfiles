{
  flake.homeModules.l10n = {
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
}
