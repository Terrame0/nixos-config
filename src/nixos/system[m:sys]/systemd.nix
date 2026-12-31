{...}: {
  systemd.coredump.settings.Coredump = {
    Storage = "none";
  };
  services.journald.settings.Journal = {
    SystemMaxUse = "1G";
    SystemMaxFileSize = "100M";
    MaxRetentionSec = "1month";
  };
}
