{ dotfiles-lib, ... }:
{
  flake.homeModules.keepassxc =
    let
      module = {
        programs.keepassxc = {
          autostart = true;
          enable = true;

          settings = {
            Browser.Enabled = true;

            FdoSecrets = {
              Enabled = true;
              ConfirmDeleteItem = false;
              ConfirmAccessItem = false;
            };

            General = {
              AutoSaveAfterEveryChange = false;
              BackupBeforeSave = true;
              BackupFilePathPattern = "backups/{DB_FILENAME}.kdbx/{DB_FILENAME}-{TIME:yyyyMMdd_hhmmss}.old.kdbx";
            };

            GUI = {
              MinimizeOnClose = true;
              MinimizeToTray = true;
              ShowTrayIcon = true;
              TrayIconAppearance = "monochrome-light";
            };

            Security = {
              ClearClipboardTimeout = 20;
              QuickUnlock = false;
              Security_HideNotes = true;
            };

            SSHAgent = {
              Enabled = true;
              UseOpenSSH = true;
              UsePageant = false;
            };
          };
        };
      };
    in
    dotfiles-lib.mkEnableModule {
      inherit module;
      name = "KeePassXC";
    };
}
