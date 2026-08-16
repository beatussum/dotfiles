{
  flake.nixosModules.networkmanager =
    { config, lib, ... }:
    let
      cfg = config.modules.networkmanager;
    in
    {
      options = {
        modules.networkmanager = lib.mkOption {
          default = { };
          description = "Manage the NetworkManager module.";

          example = lib.literalExpression ''
            {
              modules.networkmanager = {
                enable = true;
                ssids.foo.pskFile = config.sops.secrets."fooPsk".path;
              };
            }
          '';

          type = lib.types.submodule {
            options = {
              enable = lib.mkEnableOption "NetworkManager";

              ssids = lib.mkOption {
                default = { };
                description = "Configure all SSIDs managed by the module.";

                example = lib.literalExpression ''
                  {
                    bar.pskFile = config.sops.secrets."barPsk".path;
                    foo.pskFile = config.sops.secrets."fooPsk".path;
                  }
                '';

                type =
                  let
                    ssidType = lib.types.submodule {
                      options = {
                        pskFile = lib.mkOption {
                          description = "The secret file containing the network password.";
                          type = lib.types.str;
                        };
                      };
                    };
                  in
                  lib.types.attrsOf ssidType;
              };
            };
          };
        };
      };

      config = lib.mkIf cfg.enable {
        networking.networkmanager = {
          enable = true;

          ensureProfiles = {
            profiles =
              let
                intoProfile = ssid: _: {
                  connection = {
                    id = ssid;
                    type = "wifi";
                  };

                  wifi = {
                    mode = "infrastructure";
                    inherit ssid;
                  };

                  wifi-security = {
                    auth-alg = "open";
                    key-mgmt = "wpa-psk";
                  };
                };
              in
              builtins.mapAttrs intoProfile cfg.ssids;

            secrets.entries =
              let
                intoEntry = matchId: { pskFile, ... }: {
                  file = pskFile;
                  key = "psk";
                  inherit matchId;
                  matchSetting = "802-11-wireless-security";
                };
              in
              cfg.ssids |> builtins.mapAttrs intoEntry |> builtins.attrValues;
          };
        };
      };
    };
}
