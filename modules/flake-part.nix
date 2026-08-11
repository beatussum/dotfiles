{ inputs, lib, ... }:
{
  imports = with inputs; [ treefmt-nix.flakeModule ];

  _module.args.dotfiles-lib = import ./_lib.nix { inherit lib; };

  perSystem = {
    treefmt.programs.nixfmt.enable = true;
  };

  systems = [ "x86_64-linux" ];
}
