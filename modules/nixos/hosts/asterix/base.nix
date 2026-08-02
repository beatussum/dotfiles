{ inputs, self, ... }:
{
  configurations.nixos.asterix = {
    system = "x86_64-linux";

    module =
      { config, pkgs, ... }:
      {
        imports = [
          inputs.qylock.nixosModules.default
          inputs.lanzaboote.nixosModules.default
          inputs.sops-nix.nixosModules.default

          # disko
          inputs.disko.nixosModules.default
          self.diskoConfigurations.asterix

          self.nixosModules.base
          self.nixosModules.htop
          self.nixosModules.hyprland
          self.nixosModules.l10n
          self.nixosModules.matteo
          self.nixosModules.sddm
        ];

        sops = {
          defaultSopsFile = ./secrets.yaml;

          age.sshKeyPaths =
            config.services.openssh.hostKeys
            |> builtins.filter ({ type, ... }: type == "ed25519")
            |> builtins.map ({ path, ... }: path);
        };

        boot.kernelModules = [ "iwlwifi" ];
        environment.systemPackages = with pkgs; [ home-manager ];
        hardware.enableRedistributableFirmware = true;
        networking.hostName = "asterix";
        programs.fuse.enable = true;
        services.openssh.enable = true;
        system.stateVersion = "26.11";
      };
  };
}
