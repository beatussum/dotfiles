{ dotfiles-lib, inputs, ... }:
{
  flake.homeModules.caelestia =
    let
      module =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          toggle = builtins.map (id: {
            inherit id;
            enabled = true;
          });

          kitty = lib.getExe pkgs.kitty;
          systemctl = lib.getExe' pkgs.systemd "systemctl";
          yazi = lib.getExe pkgs.yazi;
        in
        {
          home.packages = with pkgs; [
            material-symbols
            nerd-fonts.caskaydia-cove
            rubik
          ];

          services.cliphist.enable = true;

          programs.caelestia = {
            enable = true;

            settings = {
              appearance = {
                anim.durations.scale = 1.2;
                transparency.enabled = true;
              };

              general = {
                apps = {
                  terminal = [ kitty ];
                  explorer = [ yazi ];
                };

                idle.timeouts = [
                  {
                    timeout = 300;
                    idleAction = "dpms off";
                    returnAction = "dpms on";
                  }

                  {
                    timeout = 600;
                    idleAction = "lock";
                  }

                  {
                    timeout = 900;

                    idleAction = [
                      systemctl
                      "suspend-then-hibernate"
                    ];
                  }
                ];
              };

              bar = {
                scrollActions.workspaces = false;
                workspaces.perMonitorWorkspaces = false;
                activeWindow.compact = true;

                statusIcons = toggle [
                  "lockStatus"
                  "audio"
                  "microphone"
                  "kbLayout"
                  "network"
                  "bluetooth"
                  "battery"
                ];

                entries = toggle [
                  "workspaces"
                  "spacer"
                  "activeWindow"
                  "spacer"
                  "tray"
                  "statusIcons"
                ];
              };

              dashboard.performance.showGpu = false;

              lock = {
                recolourLogo = true;
                enableFprint = false;
                enableHowdy = false;
              };

              osd.enableMicrophone = true;

              paths = {
                wallpaperDir = "${config.xdg.userDirs.pictures}/Wallpapers";
                lyricsDir = "${config.xdg.userDirs.music}/Lyrics";
                sessionGif = null;
                mediaGif = null;
                noNotifsPic = null;
                lockNoNotifsPic = null;
              };

              session.commands.hibernate = "suspendthenhibernate";

              utilities = {
                quickToggles = toggle [
                  "wifi"
                  "bluetooth"
                  "mic"
                  "dnd"
                ];

                toasts.nowPlaying = true;
              };
            };

            cli = {
              enable = true;

              settings = {
                theme = {
                  enableTerm = false;
                  enableHypr = false;
                  enableDiscord = false;
                  enableSpicetify = false;
                  enablePandora = false;
                  enableFuzzel = false;
                  enableBtop = false;
                  enableNvtop = false;
                  enableHtop = false;
                  enableGtk = false;
                  enableQt = false;
                  enableWarp = false;
                  enableChromium = false;
                  enableZed = false;
                  enableCava = false;
                };
              };
            };
          };
        };
    in
    dotfiles-lib.mkEnableModule {
      imports = [ inputs.caelestia-shell.homeManagerModules.default ];
      inherit module;
      name = "caelestia";
    };
}
