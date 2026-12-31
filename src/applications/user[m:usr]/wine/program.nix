{pkgs-unstable, ...}: {
  programs.wine = {
    enable = true;
    package = pkgs-unstable.wineWow64Packages.staging;
  };
}
