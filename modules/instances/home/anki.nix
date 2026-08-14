{ dotfiles-lib, ... }:
{
  flake.homeModules.anki =
    let
      module =
        { config, ... }:
        {
          programs.anki = {
            enable = true;

            profiles."${config.home.username}".sync = {
              inherit (config.modules.anki.secrets) usernameFile keyFile;
            };
          };
        };
    in
    dotfiles-lib.mkSecretModule {
      inherit module;
      name = "Anki";

      secrets = {
        usernameFile.description = "Path to a file containing the sync account username.";

        keyFile.description = ''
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
}
