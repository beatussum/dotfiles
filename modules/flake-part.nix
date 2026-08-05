{ inputs, ... }:
{
  imports = with inputs; [
    disko.flakeModule
    treefmt-nix.flakeModule
  ];

  perSystem = {
    treefmt.programs.nixfmt.enable = true;
  };

  systems = [ "x86_64-linux" ];
}
