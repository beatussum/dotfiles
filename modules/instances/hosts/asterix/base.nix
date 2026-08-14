{
  hosts.hosts.asterix = {
    system = "x86_64-linux";

    disko = {
      enable = true;

      exports.asterix = {
        enable = true;
        base = "base";
        settings.device = "/dev/nvme0n1";
      };
    };

    toplevel =
      { config, pkgs, ... }:
      {
        modules = {
          htop.enable = true;
          hyprland.enable = true;
          l10n.enable = true;
          sddm.enable = true;
        };

        boot.kernelModules = [ "iwlwifi" ];
        environment.systemPackages = with pkgs; [ home-manager ];
        hardware.enableRedistributableFirmware = true;
        networking.hostName = "asterix";
        programs.fuse.enable = true;
        services.openssh.enable = true;
        sops.defaultSopsFile = ./secrets.yaml;
        system.stateVersion = "26.11";
      };

    users.matteo = {
      enable = true;
      home.enable = true;
    };
  };
}
