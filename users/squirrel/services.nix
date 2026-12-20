{
  config,
  lib,
  pkgs,
  ...
}: let
  onThemeChange = pkgs.writeShellScript "on-theme-change" ''
    ${pkgs.procps}/bin/pkill -SIGUSR1 kitty || true
    ${pkgs.hyprland}/bin/hyprctl reload || true
  '';

  isLinux = pkgs.stdenv.hostPlatform.isLinux;
in
  lib.mkIf config.squirrelOS.host.capabilities.graphical (lib.mkMerge [
    (lib.mkIf isLinux {
      security.pam.services.quickshell = lib.mkDefault {};

      hjem.users.squirrel.programs.zesis = {
        enable = true;
        systemd.enable = true;
        inheritPath = false;
        batteriesIncluded.enable = true;
        secretTool = "oo7";
      };
    })
    {
      hjem.users.squirrel = {
        files = {
          ".config/zesis/on-theme-change".source = onThemeChange;
        };

        systemd = {
          enable = true;

          services = {
            hypridle = {
              description = "Hypridle";
              wantedBy = ["default.target"];
              after = ["graphical-session.target"];

              path = [pkgs.hypridle pkgs.quickshell pkgs.procps pkgs.coreutils pkgs.util-linux pkgs.systemd];
              serviceConfig = {
                ExecStart = "${pkgs.hypridle}/bin/hypridle";
                Restart = "on-failure";
                RestartSec = 5;
              };
            };
          };
        };
      };
    }
  ])
