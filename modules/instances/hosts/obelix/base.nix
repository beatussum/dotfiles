{
  hosts.hosts.obelix = {
    system = "x86_64-linux";

    disko = {
      enable = true;
      base = "base";
      settings.device = "/dev/nvme1n1";
    };

    toplevel =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        sops.defaultSopsFile = ./secrets.yaml;
        system.stateVersion = "26.11";
        virtualisation.virtualbox.host.enable = true;

        boot = {
          kernelModules = [
            "iwlwifi"
            "kvm-intel"
          ];

          initrd.availableKernelModules = [
            "ahci"
            "nvme"
            "sd_mod"
            "usbhid"
            "xhci_pci"
          ];
        };

        hardware = {
          cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
          enableRedistributableFirmware = true;
        };

        modules = {
          htop.enable = true;
          hyprland.enable = true;
          l10n.enable = true;
          noctalia.enable = true;
          noctalia-greeter.enable = true;
        };

        programs = {
          fuse.enable = true;
          wireshark.enable = true;
        };
      };

    users.matteo = {
      enable = true;
      home.enable = true;
    };
  };
}
