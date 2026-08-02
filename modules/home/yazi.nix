{
  flake.homeModules.yazi = {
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
      };
    };
  };
}
