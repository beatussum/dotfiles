{ inputs, ... }:
{
  imports = with inputs; [
    disko.flakeModule
    home-manager.flakeModules.default
    treefmt-nix.flakeModule
  ];

  perSystem = {
    treefmt.programs.nixfmt.enable = true;
  };

  systems = [ "x86_64-linux" ];
}
