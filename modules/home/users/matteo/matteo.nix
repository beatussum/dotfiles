{ self, inputs, ... }:
{
  configurations.home.matteo = {
    pkgs = inputs.nixpkgs.legacyPackages."x86_64-linux";

    module =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        imports = [
          inputs.caelestia-shell.homeManagerModules.default
          inputs.nur.modules.homeManager.default
          inputs.sops-nix.homeManagerModules.default

          self.homeModules.caelestia
          self.homeModules.eza
          self.homeModules.fastfetch
          self.homeModules.fonts
          self.homeModules.git
          self.homeModules.kitty
          self.homeModules.l10n
          self.homeModules.helix
          self.homeModules.hyprland
          self.homeModules.keepassxc
          self.homeModules.librewolf
          self.homeModules.nushell
          self.homeModules.rclone
          self.homeModules.starship
          self.homeModules.xdg
          self.homeModules.yazi

          # stylix
          inputs.stylix.homeModules.stylix
          self.homeModules.stylix
        ];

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
  };
}
