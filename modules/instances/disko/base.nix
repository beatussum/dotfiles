{
  disko.base.toplevel =
    {
      name,
      device,
      enrollFido2 ? true,
      ...
    }:
    {
      disk = {
        main = {
          inherit name;
          type = "disk";
          inherit device;

          content = {
            type = "gpt";

            partitions = {
              esp = {
                type = "EF00";
                inherit name;
                label = name;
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
                  inherit enrollFido2;

                  content = {
                    type = "btrfs";

                    subvolumes = {
                      "@" = {
                        mountOptions = [
                          "defaults"
                          "noatime"
                        ];

                        mountpoint = "/";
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
}
