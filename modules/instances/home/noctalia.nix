{ dotfiles-lib, ... }:
{
  flake.homeModules.noctalia =
    let
      module =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          programs.noctalia = {
            enable = true;

            settings =
              let
                output = "DP-1";

                placement_width = 2560.0;
                placement_height = 1440.0;
              in
              {
                bluetooth.connection_notifications = true;
                location.auto_locate = true;
                nightlight.enabled = true;
                notification.monitors = [ output ];
                osd.offset_x = 30;

                bar = {
                  default = {
                    enabled = false;

                    monitor."DP-1" = {
                      match = "DP-1";

                      # Placement and layering
                      enabled = true;

                      # Look
                      thickness = 38;
                      background_opacity = 0.0;

                      # Text and scale
                      scale = 1.25;
                      font_scale = .9;

                      # Widget Capsule
                      capsule = true;
                      capsule_fill = "surface_container_low";
                      capsule_radius = 6.0;

                      capsule_group = [
                        {
                          id = "workspaces_and_media";
                          fill = "surface_container";

                          members = [
                            "workspaces"
                            "spacer"
                            "media"
                          ];
                        }

                        {
                          id = "networks_and_volume";

                          members = [
                            "network"
                            "bluetooth"
                            "volume"
                          ];
                        }

                        {
                          id = "clock_and_notifications";
                          fill = "surface_container_high";

                          members = [
                            "clock"
                            "notifications"
                          ];
                        }
                      ];

                      start = [ "group:workspaces_and_media" ];
                      center = [ "active_window" ];

                      end = [
                        "tray"
                        "group:networks_and_volume"
                        "privacy"
                        "group:clock_and_notifications"
                      ];
                    };
                  };
                };

                control_center = {
                  width = 1000;

                  shortcuts =
                    let
                      mapper = type: { inherit type; };
                    in
                    [
                      "nightlight"
                      "notification"
                      "caffeine"
                      "audio"
                      "mic_mute"
                      "power_profile"
                    ]
                    |> map mapper;
                };

                desktop_widgets.widget = {
                  audio_visualizer = {
                    inherit output placement_width placement_height;
                    type = "audio_visualizer";

                    cx = 2284.0;
                    cy = 1164.0;

                    box_width = 832.0;
                    box_height = 128.0;

                    rotation = -.79;

                    settings = {
                      background = false;
                      bands = 64;
                    };
                  };

                  clock = {
                    inherit output placement_width placement_height;
                    type = "clock";

                    cx = 256.0;
                    cy = 272.0;

                    box_width = 384.0;
                    box_height = 128.0;
                  };
                };

                idle = {
                  pre_action_fade_seconds = 2.0;

                  behavior = {
                    lock = {
                      timeout = 300;
                      enabled = true;
                    };

                    screen-off = {
                      timeout = 360;
                      enabled = true;
                    };

                    suspend = {
                      timeout = 900;
                      enabled = true;
                    };
                  };

                  behavior_order = [
                    "lock"
                    "screen-off"
                    "suspend"
                  ];
                };

                lockscreen = {
                  fingerprint = false;
                  blurred_desktop = true;
                  transition_duration = 2000;
                  monitors = [ output ];
                };

                lockscreen_widgets = {
                  enabled = true;

                  widget =
                    let
                      offset = 8.0;

                      clock_x = placement_width / 2.0;
                      clock_y = 696.0;
                      clock_width = 536.0;
                      clock_height = 529.0;
                      clock_radius = 32;

                      left_width = 376.0;
                      left_height = (clock_height - 2.0 * offset) / 3.0;

                      left =
                        index: attrs:
                        {
                          inherit output placement_width placement_height;

                          cx = clock_x - (clock_width + left_width) / 2.0 - offset;
                          cy = clock_y - clock_height / 2.0 + left_height / 2.0 + index * (left_height + offset);

                          box_width = left_width;
                          box_height = left_height;
                        }
                        // attrs;
                    in
                    {
                      login-box = {
                        inherit output placement_width placement_height;
                        type = "login_box";

                        cx = clock_x;
                        cy = 1000.0;

                        box_width = 624.0;
                        box_height = 70.0;

                        settings = {
                          center_password_text = true;
                          layout = "compact";
                          show_keyboard_layout = false;
                          show_login_button = false;
                          show_password_reveal = false;
                          show_unlock_hint = false;
                        };
                      };

                      clock = {
                        inherit output placement_width placement_height;
                        type = "clock";

                        cx = clock_x;
                        cy = clock_y;

                        box_width = clock_width;
                        box_height = clock_height;

                        settings.background_radius = clock_radius;
                      };

                      calendar = {
                        inherit output placement_width placement_height;
                        type = "calendar";

                        cx = clock_x + (clock_width + left_width) / 2.0 + offset;
                        cy = clock_y;

                        box_width = left_width;
                        box_height = clock_height;

                        settings.show_events = false;
                      };

                      sysmon-cpu = left 0.0 {
                        type = "sysmon";

                        settings = {
                          stat = "cpu_usage";
                          stat2 = "cpu_temp";
                        };
                      };

                      sysmon-gpu = left 1.0 {
                        type = "sysmon";

                        settings = {
                          stat = "gpu_usage";
                          stat2 = "gpu_temp";
                        };
                      };

                      weather = left 2.0 { type = "weather"; };

                      audio-visualizer = {
                        inherit output placement_width placement_height;
                        type = "audio_visualizer";

                        cx = placement_width / 2.0;
                        cy = 917.0;

                        box_width = clock_width - 8.0 * offset;
                        box_height = 70.0;

                        settings = {
                          background = false;
                          background_radius = clock_radius;
                          color_1 = "primary";
                          color_2 = "secondary";
                          show_wave = true;
                          show_when_idle = false;
                        };
                      };
                    };

                  widget_order = [
                    "clock"

                    "audio-visualizer"
                    "calendar"
                    "login-box"
                    "sysmon-cpu"
                    "sysmon-gpu"
                    "weather"
                  ];
                };

                shell = {
                  # Privacy and network
                  offline_mode = false;
                  external_ip_enabled = false;
                  telemetry_enabled = false;
                  show_location = true;

                  # Applications
                  avatar_path = "~/.face";

                  # Settings window and setup
                  setup_wizard_enabled = false;
                  settings_window_translucent = true;

                  # Text fields and authentication
                  password_style = "random";
                  polkit_colorize_icons = true;

                  # Shape and borders
                  show_close_buttons = false;

                  animation.speed = .5;
                  panel.transparency_mode = "soft";
                  window_switcher.mru = true;

                  keyboard_layout.custom_labels = {
                    "French (AZERTY)" = "AZERTY";
                    "French (BEPO)" = "BÉPO";
                  };

                  launcher = {
                    # Layout and display
                    search_position = "top";
                    category_icons_only = true;
                    show_settings_button = false;
                    show_session_button = false;
                    app_grid = true;

                    # Behavior
                    show_app_actions = true;

                    # Provider prefixes
                    provider_prefix = ":";
                  };

                  screenshot = {
                    directory = "${config.xdg.userDirs.pictures}/Screenshots";
                    quality = 100;
                    annotate = true;
                    skip_annotate_on_copy_save = true;
                  };

                  session =
                    let
                      hyprshutdown =
                        {
                          cmd ? null,
                        }:
                        let
                          args = lib.optionalString (cmd != null) " -p \"${lib.getExe' pkgs.systemd "systemctl"} ${cmd}\"";
                        in
                        (lib.getExe pkgs.hyprshutdown) + args;
                    in
                    {
                      actions = [
                        { action = "lock"; }
                        { action = "lock_and_suspend"; }

                        {
                          action = "logout";
                          command = hyprshutdown { };
                          countdown_seconds = 5;
                        }

                        {
                          action = "shutdown";
                          countdown_seconds = 5;
                        }

                        {
                          action = "reboot";
                          countdown_seconds = 5;
                        }
                      ];

                      power = {
                        reboot = hyprshutdown { cmd = "reboot"; };
                        shutdown = hyprshutdown { cmd = "poweroff"; };
                      };
                    };
                };

                theme = {
                  source = "custom";
                  custom_palette = "stylix";
                };

                wallpaper = {
                  directory = "${config.xdg.userDirs.pictures}/Wallpapers";
                  transition_duration = 2000;

                  automation = {
                    enabled = true;
                    pause_on_fullscreen = true;
                  };
                };

                widget = {
                  privacy.hide_inactive = true;
                  tray.capsule = false;

                  active_window = {
                    capsule = false;
                    max_length = 520;
                    title_scroll = "on_hover";
                  };

                  bluetooth = {
                    show_label = true;
                    peek = true;
                  };

                  network = {
                    peek = true;
                    vpn_status = "both";
                    show_vpn_label = true;
                  };
                };
              };
          };
        };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "Noctalia";
    };
}
