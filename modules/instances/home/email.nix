{ dotfiles-lib, ... }:
{
  flake.homeModules.email =
    let
      module = {
        programs.thunderbird = {
          enable = true;

          languagePacks = [
            "fr"
            "en-US"
            "en-GB"
          ];

          profiles.matteo = {
            isDefault = true;
            settings."mail.shell.checkDefaultClient" = false;
            withExternalGnupg = true;
          };
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "e-mail";
      option = "email";
    };
}
