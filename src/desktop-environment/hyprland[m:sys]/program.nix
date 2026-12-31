{
  host,
  inputs,
  pkgs,
  ...
}: {
  programs.hyprland = {
    enable = true;
    package = inputs.hyprland.packages.${host.system}.hyprland;
    withUWSM = true;
    xwayland.enable = true;
    portalPackage = inputs.hyprland.packages.${host.system}.xdg-desktop-portal-hyprland;
  };

  environment.variables = {
    NIXOS_OZONE_WL = "1";
    GDK_BACKEND = "wayland,x11";
  };

  xdg.portal = {
    extraPortals = [pkgs.xdg-desktop-portal-gtk];
    config.hyprland.default = [
      "hyprland"
      "gtk"
    ];
  };
}
