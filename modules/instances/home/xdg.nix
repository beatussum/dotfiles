{ dotfiles-lib, ... }:
{
  flake.homeModules.xdg =
    let
      module =
        { config, pkgs, ... }:
        let
          home = config.home.homeDirectory;
        in
        {
          home.preferXdgDirectories = true;
          nix.assumeXdg = true;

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
              projects = "${home}/Projets";
              publicShare = "${home}/Public";
              templates = "${home}/Patrons";
              videos = "${home}/Videos";
            };
          };
        };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "XDG";
    };
}
