{
  flake.homeModules.git = {
    programs.git = {
      enable = true;

      settings = {
        init.defaultBranch = "main";

        user = {
          name = "Mattéo Rossillol‑‑Laruelle";
          email = "beatussum@protonmail.com";
          useConfigOnly = true;
        };
      };
    };
  };
}
