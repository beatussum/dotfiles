{ dotfiles-lib, ... }:
{
  flake.homeModules.git =
    let
      module = {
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
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "Git";
    };
}
