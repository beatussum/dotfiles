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
              "autostart.lua" = ./hyprland/autostart.lua;
              "binds.lua" = ./hyprland/binds.lua;
              "monitors.lua" = ./hyprland/monitors.lua;
              "submaps.lua" = ./hyprland/submaps.lua;
              "window_rules.lua" = ./hyprland/window_rules.lua;

              "commands.lua" = {
                autoLoad = false;

                content = lib.generators.toLua { asBindings = true; } {
                  COMMANDS = {
                    noctalia = lib.getExe config.programs.noctalia.package;
                    kitty = lib.getExe config.programs.kitty.package;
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

            settings = {
              config = {
                general = {
                  gaps_in = 2;
                  gaps_out = 10;
                  allow_tearing = true;
                };

                decoration = {
                  rounding = 5;
                  active_opacity = .9;
                  inactive_opacity = .6;
                  dim_inactive = true;
                  dim_strength = .2;

                  blur = {
                    brightness = 1.5;
                    special = true;
                  };
                };

                input =
                  let
                    kcfg = config.home.keyboard;
                  in
                  {
                    focus_on_close = 1;

                    kb_layout = kcfg.layout;
                    kb_model = kcfg.model;
                    kb_options = lib.join "," kcfg.options;
                    kb_variant = kcfg.variant;

                    touchpad = {
                      natural_scroll = true;
                      disable_while_typing = false;
                      scroll_factor = .4;
                      tap_to_click = false;
                      drag_lock = 1;
                    };
                  };

                group = {
                  insert_after_current = false;

                  groupbar = {
                    font_size = 14;
                    height = 24;
                    scrolling = false;
                    middle_click_close = false;
                    blur = true;
                  };
                };

                misc = {
                  disable_hyprland_logo = true;
                  mouse_move_enables_dpms = true;
                  key_press_enables_dpms = true;
                  session_lock_xray = true;
                  session_lock_blur = true;
                  initial_workspace_tracking = 2;
                  middle_click_paste = false;
                  render_unfocused_fps = 30;
                };

                binds = {
                  workspace_center_on = 0;
                  movefocus_cycles_groupfirst = true;
                };

                opengl = {
                  nvidia_anti_flicker = false;
                };

                render = {
                  new_render_scheduling = true;
                };

                cursor = {
                  inactive_timeout = 5;
                };

                ecosystem = {
                  no_update_news = true;
                  no_donation_nag = true;
                };
              };

              gesture = {
                fingers = 3;
                direction = "horizontal";
                action = "workspace";
              };
            };
          };
        };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "Hyprland";
    };
}
