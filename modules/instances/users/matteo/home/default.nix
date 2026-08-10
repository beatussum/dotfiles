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
        rclone.enable = true;
        starship.enable = true;
        stylix.enable = true;
        xdg.enable = true;
        yazi.enable = true;
      };

      nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "discord" ];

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

      sops = {
        age = {
          generateKey = true;
          keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
        };

        defaultSopsFile = ./secrets.yaml;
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
