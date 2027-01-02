{ dotfiles-lib, ... }:
{
  flake.homeModules.yazi =
    let
      module = { lib, pkgs, ... }: {
        programs.yazi = {
          enable = true;
          shellWrapperName = "y";

          settings = {
            mgr = {
              sort_by = "natural";
              sort_translit = true;

              mouse_events = [
                "click"
                "scroll"
                "drag"
              ];

              ratio = [
                2
                5
                3
              ];
            };

            open.prepend_rules = [
              {
                mime = "application/pdf";
                use = "open-pdf";
              }
            ];

            opener = {
              open-pdf = [
                {
                  block = true;
                  desc = "Open PDF";
                  run = "${lib.getExe' pkgs.xdg-utils "xdg-open"} %s1";
                }
              ];
            };
          };
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "Yazi";
    };
}
