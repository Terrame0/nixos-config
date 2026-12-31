{
  lib,
  pkgs,
  ...
}: {
  "todo-tree.ripgrep.ripgrep" = lib.getExe pkgs.ripgrep;
  "todo-tree.general.tags" = ["TODO" "FIXME"];
  "todo-tree.highlights.enabled" = false;
}
