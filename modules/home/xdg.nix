{
  flake.homeModules.xdg =
    { config, pkgs, ... }:
    let
      home = config.home.homeDirectory;
    in
    {
      xdg = {
        enable = true;
        autostart.enable = true;

        terminal-exec = {
          enable = true;
          settings."Hyprland" = [ "${pkgs.kitty}/share/applications/kitty.desktop" ];
        };

        userDirs = {
          enable = true;
          createDirectories = true;

          desktop = "${home}/Bureau";
          documents = "${home}/Documents";
          download = "${home}/Telechargements";
          music = "${home}/Musiques";
          pictures = "${home}/Images";
          publicShare = "${home}/Public";
          templates = "${home}/Patrons";
          videos = "${home}/Videos";
        };
      };
    };
}
