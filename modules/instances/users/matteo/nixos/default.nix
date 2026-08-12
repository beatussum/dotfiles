{
  users.matteo.nixos = {
    password = {
      enable = true;
      sopsFile = ./secrets.yaml;
    };

    toplevel =
      { pkgs, ... }:
      {
        description = "Mattéo Rossillol‑‑Laruelle";
        extraGroups = [ "wheel" ];
        isNormalUser = true;
        shell = pkgs.bash;
      };
  };
}
