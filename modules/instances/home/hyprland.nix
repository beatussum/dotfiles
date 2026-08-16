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
        let
          inherit (lib.generators) mkLuaInline;
        in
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

          wayland.windowManager.hyprland =
            let
              key = k: mkLuaInline "\"${k}\"";
              firstLevelKey = k: key "SUPER + ${k}";
              secondLevelKey = k: key "SUPER + SHIFT + ${k}";
              mkRepeating = { _args }: { _args = _args ++ [ { repeating = true; } ]; };

              directionKeys = [
                "left"
                "right"
                "up"
                "down"
              ];
            in
            {
              enable = true;
              systemd.enable = false;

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
                      kb_layout = kcfg.layout;
                      kb_model = kcfg.model;
                      kb_options = lib.join "," kcfg.options;
                      kb_variant = kcfg.variant;
                      focus_on_close = 1;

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

                  opengl.nvidia_anti_flicker = false;
                  render.new_render_scheduling = true;
                  cursor.inactive_timeout = 5;

                  ecosystem = {
                    no_update_news = true;
                    no_donation_nag = true;
                  };
                };

                monitor = [
                  {
                    output = "eDP-1";
                    mode = "1920x1080@60 -vsync";
                    position = "0x0";
                    scale = 1;
                  }
                ];

                bind =
                  let
                    general =
                      let
                        kitty = lib.getExe config.programs.kitty.package;

                        callShortcut = key: call: {
                          _args = [
                            key
                            (mkLuaInline "hl.dsp.global(\"${call}\")")
                          ];
                        };

                        execCliCmd =
                          let
                            caelestia-cli = lib.getExe config.programs.caelestia.cli.package;
                          in
                          key: cliCmd: execCmd key ("${caelestia-cli} ${cliCmd}");

                        execCmd = key: cmd: {
                          _args = [
                            key
                            (mkLuaInline "hl.dsp.exec_cmd(\"${cmd}\")")
                          ];
                        };

                        execWpctlCmd = key: cmd: execCmd key "${lib.getExe' pkgs.wireplumber "wpctl"} ${cmd}";

                        moveFocus = direction: {
                          _args = [
                            (firstLevelKey direction)
                            (mkLuaInline "hl.dsp.focus({ direction = \"${direction}\" })")
                          ];
                        };

                        moveFocusBinds = builtins.map moveFocus directionKeys;
                      in
                      [
                        (callShortcut (firstLevelKey "a") "caelestia:launcher")
                        (callShortcut (key "XF86Tools") "caelestia:nexus")
                        (callShortcut (firstLevelKey "l") "caelestia:lock")
                        (callShortcut (secondLevelKey "l") "caelestia:session")
                        (callShortcut (key "print") "caelestia:screenshot")
                        (callShortcut (key "XF86MonBrightnessDown") "caelestia:brightnessDown" |> mkRepeating)
                        (callShortcut (key "XF86MonBrightnessUp") "caelestia:brightnessUp" |> mkRepeating)
                        (execCliCmd (firstLevelKey "c") "clipboard")
                        (execCliCmd (firstLevelKey "e") "emoji -p")
                        (execCmd (firstLevelKey "return") kitty)
                        (execWpctlCmd (key "XF86AudioMute") "set-mute @DEFAULT_AUDIO_SINK@ toggle")
                        (execWpctlCmd (key "XF86AudioMicMute") "set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
                        (execWpctlCmd (key "XF86AudioLowerVolume") "set-volume @DEFAULT_AUDIO_SINK@ 5%-" |> mkRepeating)
                        (execWpctlCmd (key "XF86AudioRaiseVolume") "set-volume @DEFAULT_AUDIO_SINK@ 5%+" |> mkRepeating)

                        {
                          _args = [
                            (firstLevelKey "q")
                            (mkLuaInline "hl.dsp.window.close()")
                          ];
                        }

                        {
                          _args = [
                            (firstLevelKey "mouse:272")
                            (mkLuaInline "hl.dsp.window.drag()")

                            {
                              mouse = true;
                              drag = true;
                            }
                          ];
                        }
                      ]
                      ++ moveFocusBinds;

                    special = [
                      {
                        _args = [
                          (firstLevelKey "s")
                          (mkLuaInline "hl.dsp.workspace.toggle_special()")
                        ];
                      }

                      {
                        _args = [
                          (secondLevelKey "s")
                          (mkLuaInline "hl.dsp.window.move({ workspace = \"special\" })")
                        ];
                      }
                    ];

                    submap =
                      let
                        submap = key: name: {
                          _args = [
                            key
                            (mkLuaInline "hl.dsp.submap(\"${name}\")")
                          ];
                        };
                      in
                      [
                        (submap (firstLevelKey "g") "group")
                        (submap (firstLevelKey "r") "resize")
                        (submap (key "XF86Favorites") "special")
                        (submap (firstLevelKey "w") "window")
                      ];

                    workspace =
                      let
                        workspaceBinds =
                          f:
                          lib.imap1 f [
                            "ampersand"
                            "eacute"
                            "quotedbl"
                            "apostrophe"
                            "parenleft"
                            "minus"
                            "egrave"
                            "underscore"
                            "ccedilla"
                            "agrave"
                          ];

                        focusWorkspaceBinds =
                          let
                            focusWorkspace = index: key: {
                              _args = [
                                (firstLevelKey key)
                                (mkLuaInline "hl.dsp.focus({ workspace = ${lib.toString index} })")
                              ];
                            };
                          in
                          workspaceBinds focusWorkspace;

                        moveToWorkspaceBinds =
                          let
                            moveToWorkspace = index: key: {
                              _args = [
                                (secondLevelKey key)
                                (mkLuaInline "hl.dsp.window.move({ workspace = ${lib.toString index} })")
                              ];
                            };
                          in
                          workspaceBinds moveToWorkspace;
                      in
                      focusWorkspaceBinds ++ moveToWorkspaceBinds;
                  in
                  general ++ special ++ submap ++ workspace;

                gesture = [
                  {
                    fingers = 3;
                    direction = "horizontal";
                    action = "workspace";
                  }
                ];

                on = [
                  {
                    _args = [
                      "hyprland.start"

                      (mkLuaInline ''
                        function()
                          hl.dsp.exec_cmd("${lib.getExe config.programs.caelestia.package}")
                        end
                      '')
                    ];
                  }
                ];

                window_rule = [
                  {
                    name = "disable-transparency";
                    match.initial_class = "(librewolf|org.keepassxc.KeePassXC)";
                    opacity = "1. override 1.";
                  }

                  {
                    name = "place-keepassxc";
                    match.initial_class = "org.keepassxc.KeePassXC";
                    workspace = "special:keepassxc";
                    fullscreen = true;
                  }
                ];
              };

              submaps =
                let
                  reset = {
                    _args = [
                      (key "escape")
                      (mkLuaInline "hl.dsp.submap(\"reset\")")
                    ];
                  };
                in
                {
                  group.settings.bind =
                    let
                      groupBinds =
                        let
                          group = { k, cmd }: {
                            _args = [
                              (key k)
                              (mkLuaInline "hl.dsp.group.${cmd}")
                            ];
                          };
                        in
                        builtins.map group [
                          {
                            k = "g";
                            cmd = "toggle()";
                          }

                          {
                            k = "left";
                            cmd = "prev()";
                          }

                          {
                            k = "right";
                            cmd = "next()";
                          }

                          {
                            k = "l";
                            cmd = "lock_active()";
                          }
                        ];
                    in
                    groupBinds ++ [ reset ];

                  resize.settings.bind =
                    let
                      resizeBinds =
                        let
                          resize =
                            {
                              k,
                              x,
                              y,
                            }:
                            {
                              _args = [
                                (key k)
                                (mkLuaInline "hl.dsp.window.resize({ x = ${builtins.toString x}, y = ${builtins.toString y}, relative = true })")
                              ];
                            }
                            |> mkRepeating;
                        in
                        builtins.map resize [
                          {
                            k = "left";
                            x = -50;
                            y = 0;
                          }

                          {
                            k = "right";
                            x = 50;
                            y = 0;
                          }

                          {
                            k = "down";
                            x = 0;
                            y = 50;
                          }

                          {
                            k = "up";
                            x = 0;
                            y = -50;
                          }
                        ];
                    in
                    resizeBinds ++ [ reset ];

                  special = {
                    settings.bind =
                      let
                        toggleBinds =
                          let
                            toggle =
                              {
                                k,
                                name ? "",
                              }:
                              {
                                _args = [
                                  (key k)
                                  (mkLuaInline "hl.dsp.workspace.toggle_special(\"${name}\")")
                                ];
                              };
                          in
                          builtins.map toggle [
                            { k = "XF86Favorites"; }

                            {
                              k = "k";
                              name = "keepassxc";
                            }
                          ];
                      in
                      toggleBinds;

                    onDispatch = "reset";
                  };

                  window.settings.bind =
                    let
                      moveIntoOrCreateGroupBinds =
                        let
                          move = k: {
                            _args = [
                              (firstLevelKey k)
                              (mkLuaInline "hl.dsp.window.move({ into_or_create_group = \"${k}\" })")
                            ];
                          };
                        in
                        builtins.map move directionKeys;

                      moveOutGroup =
                        let
                          move = k: {
                            _args = [
                              (secondLevelKey k)
                              (mkLuaInline "hl.dsp.window.move({ out_of_group = \"${k}\" })")
                            ];
                          };
                        in
                        builtins.map move directionKeys;

                      swapBinds =
                        let
                          swap = k: {
                            _args = [
                              (key k)
                              (mkLuaInline "hl.dsp.window.swap({ direction = \"${k}\" })")
                            ];
                          };
                        in
                        builtins.map swap directionKeys;
                    in
                    moveIntoOrCreateGroupBinds ++ moveOutGroup ++ swapBinds ++ [ reset ];
                };
            };
        };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "Hyprland";
    };
}
