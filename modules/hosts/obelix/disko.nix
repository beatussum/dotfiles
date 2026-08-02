{ lib, ... }:
{
  flake.diskoConfigurations.obelix = {
    disko = {
      devices = {
        disk = {
          main = {
            name = "obelix";
            type = "disk";
            device = lib.mkDefault "/dev/sda";
            imageSize = "8G";

            content = {
              type = "gpt";

              partitions = {
                esp = {
                  type = "EF00";
                  name = "obelix";
                  label = "obelix";
                  size = "512M";

                  content = {
                    type = "filesystem";
                    mountpoint = "/boot";
                    format = "vfat";

                    mountOptions = [
                      "defaults"
                      "nosuid"
                      "nodev"
                      "noexec"
                      "relatime"
                      "umask=0077"
                    ];
                  };
                };

                luks = {
                  type = "8309";
                  name = "crypted";
                  label = "crypted";
                  size = "100%";

                  content = {
                    type = "luks";
                    name = "crypted";
                    enrollFido2 = true;

                    content = {
                      type = "btrfs";

                      subvolumes = {
                        "@" = {
                          mountpoint = "/";

                          mountOptions = [
                            "defaults"
                            "noatime"
                          ];
                        };

                        "@home" = {
                          mountOptions = [
                            "defaults"
                            "noatime"
                            "nodev"
                            "nosuid"
                          ];

                          mountpoint = "/home";
                        };

                        "@local" = {
                          mountOptions = [
                            "defaults"
                            "noatime"
                            "nodev"
                          ];

                          mountpoint = "/usr/local";
                        };

                        "@nix" = {
                          mountOptions = [
                            "defaults"
                            "noatime"
                            "nodev"
                          ];

                          mountpoint = "/nix";
                        };

                        "@root" = {
                          mountOptions = [
                            "defaults"
                            "noatime"
                            "nodev"
                            "nosuid"
                          ];

                          mountpoint = "/root";
                        };

                        "@var" = {
                          mountOptions = [
                            "defaults"
                            "noatime"
                            "nodev"
                          ];

                          mountpoint = "/var";

                          swap."swapfile" = {
                            size = "16G";
                            path = "swapfile";
                          };
                        };
                      };
                    };
                  };
                };
              };
            };
          };
        };
      };
    };
  };
}
