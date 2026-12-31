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
        isNormalUser = true;
        shell = pkgs.bash;

        extraGroups = [
          "networkmanager"
          "vboxusers"
          "wheel"
          "wireshark"
        ];
      };
  };
}
