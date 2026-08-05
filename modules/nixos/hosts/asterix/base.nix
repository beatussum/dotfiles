{ inputs, self, ... }:
{
  configurations.toplevel.asterix = {
    enableDisko = true;
    system = "x86_64-linux";

    toplevel =
      { config, pkgs, ... }:
      {
        imports = [
          inputs.sops-nix.nixosModules.default

          self.nixosModules.base
          self.nixosModules.htop
          self.nixosModules.hyprland
          self.nixosModules.l10n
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

    users.matteo = {
      enable = true;
      home.enable = true;
    };
  };
}
