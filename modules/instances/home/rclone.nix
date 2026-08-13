{
  flake.homeModules.rclone =
    { config, lib, ... }:
    {
      options = {
        modules.rclone = lib.mkOption {
          default = { };
          description = "Manage the Rclone module.";

          example = lib.literalExpression ''
            {
              rclone = {
                enable = true;

                secrets = {
                  api_key = config.sops.secrets."services/filen/api_key".path;
                  email = config.sops.secrets."services/filen/email".path;
                  password = config.sops.secrets."services/filen/password".path;
                };
              };
            }
          '';

          type = lib.types.submodule {
            options = {
              enable = lib.mkEnableOption "Rclone";

              secrets = lib.mkOption {
                description = ''
                  Sensitive configuration values such as passwords, API keys, and tokens. These
                  must be provided as file paths to the secrets, which will be read at activation
                  time.

                  These values are expanded in a shell context within the rclone-config
                  service (a systemd user service on Linux, a launchd agent on macOS), so
                  you can use bash features like command substitution or variable expansion
                  (e.g. "''${XDG_RUNTIME_DIR}" on Linux, as used by agenix).
                '';

                example = lib.literalExpression ''
                  {
                    secrets = {
                      api_key = config.sops.secrets."services/filen/api_key".path;
                      email = config.sops.secrets."services/filen/email".path;
                      password = config.sops.secrets."services/filen/password".path;
                    };
                  }
                '';

                type = lib.types.submodule {
                  options =
                    let
                      option =
                        key:
                        {
                          name ? lib.toSentenceCase key,
                          section ? key,
                        }:
                        lib.mkOption {
                          example = lib.literalExpression "config.sops.secrets.\"services/filen/${key}\".path";
                          type = lib.types.str;

                          description = ''
                            ${name} for your Filen account.

                            You can see the [corresponding Rclone documentation page](https://rclone.org/filen/#filen-${section}) for more information.
                          '';
                        };
                    in
                    builtins.mapAttrs option {
                      "email" = { };
                      "password" = { };

                      "api_key" = {
                        name = "API Key";
                        section = "api-key";
                      };
                    };
                };
              };
            };
          };
        };
      };

      config = lib.mkIf config.modules.rclone.enable {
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
    };
}
