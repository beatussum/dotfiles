{
  hosts.hosts.obelix = {
    system = "x86_64-linux";

    disko = {
      enable = true;
      base = "base";
      settings.device = "/dev/nvme1n1";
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

        programs.fuse.enable = true;
        sops.defaultSopsFile = ./secrets.yaml;
        system.stateVersion = "26.11";
      };

    users.matteo = {
      enable = true;
      home.enable = true;
    };
  };
}
