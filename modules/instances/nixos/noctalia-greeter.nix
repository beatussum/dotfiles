{ dotfiles-lib, ... }:
{
  flake.nixosModules.noctalia-greeter =
    let
      module = { pkgs, settings, ... }: {
        services.displayManager.noctalia-greeter = {
          enable = true;
          passwordlessSyncUsers = [ "matteo" ];

          cursorTheme = {
            name = "BreezeX-RosePine-Linux";
            package = pkgs.rose-pine-cursor;
          };

          settings = {
            appearance.scheme_selector_position = "hidden";
            cursor.size = 32;
            keyboard = { inherit (settings.keyboard) layout variant options; };
            session.default = "Hyprland (uwsm-managed)";

            output = {
              use_synced_settings = false;
              name = "DP-1";
              width = 3840;
              height = 2160;
              refresh_rate = 60;
              scale = 1.5;
            };
          };
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "Noctalia Greeter";
      option = "noctalia-greeter";
    };
}
