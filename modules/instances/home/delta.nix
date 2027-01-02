{ dotfiles-lib, ... }:
{
  flake.homeModules.delta =
    let
      module = {
        programs.delta = {
          enable = true;
          enableGitIntegration = true;
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "delta";
    };
}
