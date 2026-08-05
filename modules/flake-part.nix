args@{ inputs, ... }:
{
  imports = with inputs; [
    disko.flakeModule
    treefmt-nix.flakeModule
  ];

  _module.args.dotfiles-lib = import ./_lib.nix args;

  perSystem = {
    treefmt.programs.nixfmt.enable = true;
  };

  systems = [ "x86_64-linux" ];
}
