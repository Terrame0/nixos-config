{
  osConfig,
  config,
  pkgs-unstable,
  ...
}: {
  vpn.whitelist = [
    "lutris.net"
    "lutris.nyc3.cdn.digitaloceanspaces.com"
    "libretro.com"
  ];
  programs.lutris = with pkgs-unstable; {
    enable = true;
    steamPackage = osConfig.programs.steam.package;
    protonPackages = [proton-ge-bin];
    winePackages = [config.programs.wine.package];
  };
}
