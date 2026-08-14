{ dotfiles-lib, lib, ... }:
{
  flake.homeModules.rclone =
    let
      module =
        { config, ... }:
        {
          programs.rclone = {
            enable = true;

            remotes."Filen" = {
              inherit (config.modules.rclone) secrets;
              config.type = "filen";

              mounts."/" = {
                enable = true;
                mountPoint = "${config.home.homeDirectory}/Filen";
              };
            };
          };
        };
    in
    dotfiles-lib.mkSecretModule {
      inherit module;
      name = "Rclone";

      secrets =
        let
          generateDescription =
            key:
            {
              name ? lib.toSentenceCase key,
              section ? key,
            }:
            {
              description = ''
                ${name} for your Filen account.

                You can see the [corresponding Rclone documentation page](https://rclone.org/filen/#filen-${section}) for more information.
              '';
            };
        in
        builtins.mapAttrs generateDescription {
          "email" = { };
          "password" = { };

          "api_key" = {
            name = "API Key";
            section = "api-key";
          };
        };
    };
}
