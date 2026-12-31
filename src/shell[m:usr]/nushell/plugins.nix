{pkgs-unstable, ...}: let
in {
  programs.nushell.plugins = with pkgs-unstable.nushellPlugins; [
    formats
    gstat
    polars
    skim
    query
  ];
}
