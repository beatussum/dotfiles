{ dotfiles-lib, ... }:
{
  flake.homeModules.hyprland =
    let
      module =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          home =
            let
              inherit (pkgs) rose-pine-hyprcursor;
            in
            {
              packages = [ pkgs.rose-pine-cursor ];

              pointerCursor = {
                enable = true;
                dotIcons.enable = false;
                hyprcursor.enable = true;
                name = lib.getName rose-pine-hyprcursor;
                package = rose-pine-hyprcursor;
              };

              sessionVariables.XCURSOR_THEME = "BreezeX-RosePine-Linux";
            };

          wayland.windowManager.hyprland = {
            enable = true;
            systemd.enable = false;

            extraLuaFiles = {
              "binds.lua" = ./hyprland/binds.lua;
              "main.lua" = ./hyprland/main.lua;
              "monitors.lua" = ./hyprland/monitors.lua;
              "submaps.lua" = ./hyprland/submaps.lua;

              "commands.lua" = {
                autoLoad = false;

                content = lib.generators.toLua { asBindings = true; } {
                  COMMANDS = {
                    caelestia = lib.getExe config.programs.caelestia.package;
                    caelestia-cli = lib.getExe config.programs.caelestia.cli.package;
                    kitty = lib.getExe config.programs.kitty.package;
                    wpctl = lib.getExe' pkgs.wireplumber "wpctl";
                  };
                };
              };

              "constants.lua" = {
                autoLoad = false;
                content = ./hyprland/constants.lua;
              };

              "utils.lua" = {
                autoLoad = false;
                content = ./hyprland/utils.lua;
              };
            };

            settings.config.input =
              let
                kcfg = config.home.keyboard;
              in
              {
                kb_layout = kcfg.layout;
                kb_model = kcfg.model;
                kb_options = lib.join "," kcfg.options;
                kb_variant = kcfg.variant;
              };
          };
        };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "Hyprland";
    };
}
