{
  pkgs,
  pkgs-compat,
  ...
}: {
  home.packages = with pkgs; [
    # freecad
    # rawtherapee
    # inkscape
    pkgs-compat.lazarus-qt6
    pcsx2
    eog
    gedit
    baobab
    pinta
    aria2
    discord
  ];
}
