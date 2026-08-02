{
  flake.nixosModules.sddm =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.rose-pine-cursor ];

      programs.qylock = {
        enable = true;
        theme = "material-you";
        quickshell.enable = false;
      };

      services.displayManager.sddm = {
        enable = true;

        settings.Theme = {
          CursorTheme = "BreezeX-RosePine-Linux";
          CursorSize = 32;
        };

        wayland = {
          enable = true;
          compositor = "kwin";
        };
      };
    };
}
