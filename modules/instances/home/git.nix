{ dotfiles-lib, ... }:
{
  flake.homeModules.git =
    let
      module = {
        programs.git = {
          enable = true;

          settings = {
            init.defaultBranch = "main";

            commit.gpgSign = true;
            push.gpgSign = true;

            user = {
              name = "Mattéo Rossillol‑‑Laruelle";
              email = "beatussum@protonmail.com";
              signingkey = "AED09DB71217172E";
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
