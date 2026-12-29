{ dotfiles-lib, ... }:
{
  flake.homeModules.signal-desktop =
    let
      module =
        { lib, pkgs, ... }:
        let
          inherit (pkgs) signal-desktop;
        in
        {
          home.packages = [ signal-desktop ];

          xdg = {
            enable = lib.mkDefault true;

            autostart = {
              enable = lib.mkDefault true;

              entries =
                let
                  inherit (signal-desktop) desktopItems;
                  hasOneDesktopFile = builtins.length desktopItems == 1;

                  desktopFilePaths =
                    let
                      toDesktopFilePath = desktopItem@{ destination, ... }: "${desktopItem}/${destination}";
                    in
                    desktopItems |> builtins.map toDesktopFilePath;
                in
                lib.throwIfNot hasOneDesktopFile "Signal for Desktop show have exactly one desktop entry"
                  desktopFilePaths;
            };
          };
        };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "Signal for Desktop";
      option = "signal-desktop";
    };
}
