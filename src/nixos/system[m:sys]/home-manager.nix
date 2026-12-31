{
  inputs,
  host,
  ...
}: {
  imports = [inputs.home-manager.nixosModules.home-manager];
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
  };

  # FIXME
  # -- GIO_USE_VFS=local keeps gvfs off the activation's private bus (~/.gvfs), home-manager#10203
  systemd.services."home-manager-${host.username}".environment.GIO_USE_VFS = "local";
}
