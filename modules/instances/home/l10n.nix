{ dotfiles-lib, ... }:
{
  flake.homeModules.l10n = dotfiles-lib.mkEnableModule {
    module = { settings, ... }: { home = { inherit (settings) keyboard; }; };
    name = "localization support";
    option = "l10n";
  };
}
