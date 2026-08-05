{ dotfiles-lib, ... }:
{
  flake.homeModules.rclone =
    let
      module =
        { config, pkgs, ... }:
        {
          programs.rclone = {
            enable = true;

            remotes."Filen" = {
              config.type = "filen";

              mounts."/" = {
                enable = true;
                mountPoint = "${config.home.homeDirectory}/Filen";
              };

              secrets = {
                email = config.sops.secrets."services/filen/email".path;
                password = config.sops.secrets."services/filen/password".path;
                api_key = config.sops.secrets."services/filen/api_key".path;
              };
            };

            requiresUnit = "sops-nix.service";
          };

          sops.secrets = {
            "services/filen/email" = { };
            "services/filen/password" = { };
            "services/filen/api_key" = { };
          };
        };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "Rclone";
    };
}
