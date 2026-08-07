{ inputs, ... }:
{
  flake.users.matteo.nixos =
    { config, pkgs, ... }:
    {
      imports = [ inputs.sops-nix.nixosModules.default ];

      sops.secrets."password_hash" = {
        neededForUsers = true;
        sopsFile = ./secrets.yaml;
      };

      users.users.matteo = {
        description = "Mattéo Rossillol‑‑Laruelle";
        extraGroups = [ "wheel" ];
        isNormalUser = true;
        hashedPasswordFile = config.sops.secrets."password_hash".path;
        shell = pkgs.bash;
      };
    };
}
