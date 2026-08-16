{ inputs, ... }:
{
  hosts.base = {
    base =
      let
        ssids = [
          "Freebox-MRL"
          "SFR_A75F"
        ];

        ssidsWithPskFileName =
          let
            withPskFileName = name: {
              inherit name;

              value = {
                pskFileName = "NetworkManager passwords/${name}";
              };
            };
          in
          ssids |> builtins.map withPskFileName |> builtins.listToAttrs;
      in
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

        modules.networkmanager = {
          enable = true;

          ssids =
            let
              withPskFile = _: { pskFileName, ... }: {
                pskFile = config.sops.secrets."${pskFileName}".path;
              };
            in
            builtins.mapAttrs withPskFile ssidsWithPskFileName;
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

        sops = {
          age.sshKeyPaths =
            config.services.openssh.hostKeys
            |> builtins.filter ({ type, ... }: type == "ed25519")
            |> builtins.map ({ path, ... }: path);

          secrets =
            let
              intoSecret =
                _:
                { pskFileName, ... }:
                lib.nameValuePair pskFileName { sopsFile = ./secrets.yaml; };
            in
            lib.mapAttrs' intoSecret ssidsWithPskFileName;
        };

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
