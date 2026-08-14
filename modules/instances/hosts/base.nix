{ inputs, ... }:
{
  hosts.base = {
    base =
      { config, pkgs, ... }:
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

        networking = {
          networkmanager.enable = true;
          wireless.enable = true;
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
