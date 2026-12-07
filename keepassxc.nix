{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    keepassxc
    rclone
  ];

  systemd.user.services.keepassxc = {
    description = "KeePassXC password manager";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.keepassxc}/bin/keepassxc --minimized";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

  services.syncthing = {
    enable = true;
    user = "juliano";
    group = "users";
    dataDir = "/home/juliano/.local/share/syncthing";
    configDir = "/home/juliano/.config/syncthing";
    openDefaultPorts = true;
  };

  systemd.user.services.keepass-gdrive-backup = {
    description = "Backup KeePassXC database to Google Drive";
    unitConfig = {
      ConditionPathExists = [
        "%h/.config/rclone/rclone.conf"
        "%h/.local/share/syncthing/keepass"
      ];
    };
    serviceConfig = {
      Type = "oneshot";
      ExecStartPre = "${pkgs.coreutils}/bin/sleep 3";
      ExecStart = "${pkgs.rclone}/bin/rclone copy --include=*.kdbx %h/.local/share/syncthing/keepass gdrive:Backups/keepass";
    };
  };

  systemd.user.paths.keepass-gdrive-backup = {
    description = "Watch KeePassXC database for Google Drive backup";
    wantedBy = [ "default.target" ];
    pathConfig = {
      PathChanged = "%h/.local/share/syncthing/keepass";
    };
  };
}
