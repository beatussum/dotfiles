{ dotfiles-lib, inputs, ... }:
{
  flake.nixosModules.sddm =
    let
      module =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          environment.systemPackages = [ pkgs.rose-pine-cursor ];

          programs.qylock = {
            enable = true;
            theme = "material-you";
            quickshell.enable = false;
          };

          services.displayManager.sddm = {
            enable = true;

            settings.Theme = {
              CursorTheme = "BreezeX-RosePine-Linux";
              CursorSize = 64;
            };

            wayland = {
              enable = true;

              compositorCommand =
                let
                  ini =
                    let
                      licfg = config.services.libinput.mouse;
                      xcfg = config.services.xserver.xkb;

                      mkSectionName =
                        input:
                        lib.splitString "-" input
                        |> builtins.head
                        |> lib.escape [
                          "["
                          "]"
                        ];
                    in
                    (pkgs.formats.ini { inherit mkSectionName; }).generate "weston.ini" {
                      core = {
                        backend = "drm";
                        require-outputs = "all-found";
                        shell = "kiosk";
                        xwayland = false;
                      };

                      keyboard = {
                        keymap_model = xcfg.model;
                        keymap_layout = xcfg.layout;
                        keymap_variant = xcfg.variant;
                        keymap_options = xcfg.options;
                      };

                      libinput = {
                        enable-tap = licfg.tapping;
                        left-handed = licfg.leftHanded;
                      };

                      output-0 = {
                        name = "HDMI-A-1";
                        mode = "off";
                      };

                      output-1 = {
                        name = "DP-1";
                        mode = "3840x2160@60";
                        scale = 1.5;
                      };

                      output-2 = {
                        name = "DP-2";
                        mode = "off";
                      };
                    };
                in
                "${lib.getExe pkgs.weston} -c ${ini}";
            };
          };
        };
    in
    dotfiles-lib.mkEnableModule {
      imports = [ inputs.qylock.nixosModules.default ];
      inherit module;
      name = "SDDM";
    };
}
