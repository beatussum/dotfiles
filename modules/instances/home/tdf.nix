{ dotfiles-lib, ... }:
{
  flake.homeModules.tdf =
    let
      module =
        { lib, pkgs, ... }:
        let
          inherit (pkgs) tdf;

          desktopItem = pkgs.makeDesktopItem {
            name = "me.itsjunetime.tdf";
            desktopName = lib.getName tdf;
            genericName = "PDF Viewer";
            noDisplay = true;
            comment = "A terminal-based PDF viewer";
            exec = "${lib.getExe tdf} %f";
            terminal = true;
            mimeTypes = [ "application/pdf" ];

            categories = [
              "Office"
              "Viewer"
            ];
          };
        in
        {
          home.packages = [
            desktopItem
            tdf
          ];

          xdg = {
            enable = lib.mkDefault true;

            mimeApps = {
              enable = lib.mkDefault true;
              defaultApplicationPackages = [ desktopItem ];
            };
          };
        };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "tdf";
    };
}
