{ dotfiles-lib, ... }:
{
  flake.nixosModules.noctalia =
    let
      module = {
        programs.noctalia = {
          enable = true;
          recommendedServices.enable = true;
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "Noctalia";
    };
}
