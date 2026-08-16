{ inputs, lib, ... }:
{
  hosts.base = {
    base =
      let
        networkmanager =
          let
            profiles =
              let
                intoProfile =
                  ssid:
                  let
                    secret = "NetworkManager passwords/${ssid}";
                  in
                  { config, ... }: {
                    networking.networkmanager.ensureProfiles = {
                      profiles."${ssid}" = {
                        connection = {
                          id = ssid;
                          type = "wifi";
                        };

                        wifi = {
                          mode = "infrastructure";
                          inherit ssid;
                        };

                        wifi-security = {
                          auth-alg = "open";
                          key-mgmt = "wpa-psk";
                        };
                      };

                      secrets.entries = [
                        {
                          file = config.sops.secrets."${secret}".path;
                          key = "psk";
                          matchId = ssid;
                          matchSetting = "802-11-wireless-security";
                        }
                      ];
                    };

                    sops.secrets."${secret}" = {
                      sopsFile = ./secrets.yaml;
                    };
                  };
              in
              builtins.map intoProfile [
                "Freebox-MRL"
                "SFR_A75F"
              ];
          in
          lib.mkMerge ([ { networking.networkmanager.enable = true; } ] ++ profiles);

        toplevel =
          {
            config,
            lib,
            pkgs,
            ...
          }:
          {
            imports = [ inputs.lanzaboote.nixosModules.default ];

            boot = {
              initrd.systemd.enable = true;
              loader.systemd-boot.editor = false;
              tmp.cleanOnBoot = true;

              lanzaboote = {
                enable = true;
                autoGenerateKeys.enable = true;
                autoEnrollKeys.enable = true;
                pkiBundle = "/var/lib/sbctl";
              };
            };

            environment = {
              defaultPackages = with pkgs; [ vulnix ];
              systemPackages = with pkgs; [ sops ];
            };

            hardware = {
              bluetooth = {
                enable = true;
                settings.Policy.AutoEnable = false;
              };

              nitrokey.enable = true;
            };

            nix.settings = {
              use-xdg-base-directories = true;

              experimental-features = [
                "flakes"
                "nix-command"
                "pipe-operators"
              ];
            };

            services = {
              openssh.generateHostKeys = true;
              power-profiles-daemon.enable = true;
              udisks2.enable = true;
              upower.enable = true;
            };

            sops.age.sshKeyPaths =
              config.services.openssh.hostKeys
              |> builtins.filter ({ type, ... }: type == "ed25519")
              |> builtins.map ({ path, ... }: path);

            users = {
              mutableUsers = false;
              users.root.hashedPassword = "!";
            };

            programs.git.enable = true;
          };
      in
      lib.mkMerge [
        networkmanager
        toplevel
      ];

    settings = {
      keyboard = {
        layout = "fr,fr";
        model = "pc104";

        options = [
          "grp:shift_caps_toggle"
          "nbsp:level3"
        ];

        variant = "azerty,bepo";
      };
    };
  };
}
