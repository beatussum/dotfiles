{ inputs, self, ... }:
{
  configurations.nixos.obelix = {
    system = "x86_64-linux";

    module =
      { pkgs, ... }:
      {
        imports = [
          inputs.qylock.nixosModules.default
          inputs.sops-nix.nixosModules.default

          # disko
          inputs.disko.nixosModules.default
          self.diskoConfigurations.obelix

          self.nixosModules.base
          self.nixosModules.htop
          self.nixosModules.hyprland
          self.nixosModules.l10n
          self.nixosModules.matteo
          self.nixosModules.sddm
        ];

        sops.defaultSopsFile = ./secrets.yaml;
        environment.systemPackages = with pkgs; [ home-manager ];
        networking.hostName = "obelix";
        programs.fuse.enable = true;
        services.openssh.enable = true;
        system.stateVersion = "26.11";
        virtualisation.virtualbox.guest.enable = true;
      };
  };
}
