{ inputs, ... }:
{
  users.matteo.home.toplevel =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.sops-nix.homeManagerModules.default ];

      modules = {
        delta.enable = true;
        email.enable = true;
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
        noctalia.enable = true;
        nushell.enable = true;
        signal-desktop.enable = true;
        starship.enable = true;
        stylix.enable = true;
        tdf.enable = true;
        xdg.enable = true;
        yazi.enable = true;
        vim.enable = true;
        zoxide.enable = true;

        anki = {
          enable = true;

          secrets = {
            usernameFile = config.sops.secrets."services/anki/username".path;
            keyFile = config.sops.secrets."services/anki/key".path;
          };
        };

        rclone = {
          enable = true;

          secrets = {
            api_key = config.sops.secrets."services/filen/api_key".path;
            email = config.sops.secrets."services/filen/email".path;
            password = config.sops.secrets."services/filen/password".path;
          };
        };
      };

      nixpkgs = {
        overlays = [ inputs.fenix.overlays.default ];

        config.allowUnfreePredicate =
          pkg:
          builtins.elem (lib.getName pkg) [
            "discord"
            "discord-unwrapped"
          ];
      };

      programs = {
        bat.enable = true;
        btop.enable = true;
        calibre.enable = true;
        discord.enable = true;
        gcc.enable = true;
        gpg.enable = true;
        nix-index.enable = true;
        nix-your-shell.enable = true;
        yt-dlp.enable = true;
      };

      services = {
        awww.enable = true;
        protonmail-bridge.enable = true;
        ssh-agent.enable = true;

        gpg-agent = {
          enable = true;
          pinentry.package = pkgs.pinentry-qt;
        };
      };

      sops = {
        defaultSopsFile = ./secrets.yaml;

        age = {
          generateKey = true;
          keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
        };

        secrets = {
          "services/anki/username" = { };
          "services/anki/key" = { };

          "services/filen/api_key" = { };
          "services/filen/email" = { };
          "services/filen/password" = { };
        };
      };

      home = {
        stateVersion = "26.05";

        packages =
          with pkgs;
          let
            fenix = pkgs.fenix.complete.withComponents [
              "cargo"
              "clippy"
              "rust-src"
              "rustc"
              "rustfmt"
            ];
          in
          [
            cgdb
            comma
            deadnix
            dix
            duf
            fenix
            ffsend
            gimp
            imagemagick
            inkscape
            mkvtoolnix
            nil
            nix-search-tv
            proton-vpn
            typst
            virtualbox
            vlc
            vulnix
            wireshark

            # MediaInfo
            mediainfo
            mediainfo-gui

            # Nitrokey packages
            # nitrokey-app2
            pynitrokey
          ];
      };
    };
}
