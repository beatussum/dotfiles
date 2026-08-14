{
  flake.homeModules.anki =
    { config, lib, ... }:
    {
      options = {
        modules.anki = lib.mkOption {
          default = { };
          description = "Manage the Anki module.";

          example = lib.literalExpression ''
            {
              anki = {
                enable = true;

                secrets = {
                  usernameFile = config.modules.sops.secrets."services/anki/username".path;
                  keyFile = config.modules.sops.secrets."services/anki/key".path;
                };
              };
            }
          '';

          type = lib.types.submodule {
            options = {
              enable = lib.mkEnableOption "Anki";

              secrets = lib.mkOption {
                description = ''
                  Sensitive configuration values such as passwords, API keys, and tokens. These
                  must be provided as file paths to the secrets, which will be read at activation
                  time.
                '';

                example = lib.literalExpression ''
                  {
                    secrets = {
                      usernameFile = config.modules.sops.secrets."services/anki/username".path;
                      keyFile = config.modules.sops.secrets."services/anki/key".path;
                    };
                  }
                '';

                type = lib.types.submodule {
                  options = {
                    usernameFile = lib.mkOption {
                      description = "Path to a file containing the sync account username.";
                      example = lib.literalExpression "config.modules.sops.secrets.\"services/anki/username\".path";
                      type = lib.types.path;
                    };

                    keyFile = lib.mkOption {
                      example = lib.literalExpression "config.modules.sops.secrets.\"services/anki/key\".path";
                      type = lib.types.path;

                      description = ''
                        Path to a file containing the sync account sync key. This is different from
                        the account password.


                        To get the sync key, follow these steps:


                        - Enable this Home Manager module: `programs.anki.enable = true`
                        - Open Anki.
                        - Navigate to the sync settings page. (Tools > Preferences > Syncing)
                        - Log in to your AnkiWeb account.
                        - Select "Yes" to the prompt about saving preferences and syncing.
                        - A Home Manager warning prompt will show. Select "Show details...".
                        - Get your sync key from the message: "syncKey changed from \`None\` to \`<YOUR SYNC KEY WILL BE HERE>\`"
                      '';
                    };
                  };
                };
              };
            };
          };
        };
      };

      config = lib.mkIf config.modules.anki.enable {
        programs.anki = {
          enable = true;

          profiles."${config.home.username}".sync = {
            inherit (config.modules.anki.secrets) usernameFile keyFile;
          };
        };
      };
    };
}
