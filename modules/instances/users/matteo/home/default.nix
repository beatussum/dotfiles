{
  users.matteo.home.toplevel =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      modules = {
        caelestia.enable = true;
        eza.enable = true;
        fastfetch.enable = true;
        fonts.enable = true;
        git.enable = true;
        kitty.enable = true;
        l10n.enable = true;
        helix.enable = true;
        hyprland.enable = true;
        keepassxc.enable = true;
        librewolf.enable = true;
        nushell.enable = true;
        starship.enable = true;
        stylix.enable = true;
        xdg.enable = true;
        yazi.enable = true;

        anki = {
          enable = true;

          secrets = {
            usernameFile = config.modules.sops.secrets."services/anki/username".path;
            keyFile = config.modules.sops.secrets."services/anki/key".path;
          };
        };

        rclone = {
          enable = true;

          secrets = {
            api_key = config.modules.sops.secrets."services/filen/api_key".path;
            email = config.modules.sops.secrets."services/filen/email".path;
            password = config.modules.sops.secrets."services/filen/password".path;
          };
        };

        sops = {
          enable = true;
          defaultSopsFile = ./secrets.yaml;

          secrets = {
            "services/anki/username" = { };
            "services/anki/key" = { };

            "services/filen/api_key" = { };
            "services/filen/email" = { };
            "services/filen/password" = { };
          };
        };
      };

      nixpkgs.config.allowUnfreePredicate =
        pkg:
        builtins.elem (lib.getName pkg) [
          "discord"
          "discord-unwrapped"
        ];

      programs = {
        bat.enable = true;
        discord.enable = true;
        nix-index.enable = true;
        nix-your-shell.enable = true;
        zoxide.enable = true;
      };

      services = {
        awww.enable = true;
        protonmail-bridge.enable = true;
        ssh-agent.enable = true;
      };

      home = {
        homeDirectory = "/home/matteo";
        username = "matteo";
        stateVersion = "26.05";

        packages = with pkgs; [
          cgdb
          comma
          nil
          nitrokey-app2
          nix-search-tv
          proton-vpn
          pynitrokey
          signal-desktop
          vlc
        ];
      };
    };
}
