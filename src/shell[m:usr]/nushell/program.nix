args @ {
  lib,
  sundry,
  pkgs-unstable,
  root,
  flake-file-tree,
  ...
}: {
  programs.carapace = {
    enable = true;
    enableNushellIntegration = true;
  };
  programs.nushell = {
    enable = true;
    package = pkgs-unstable.nushell;
    loadSessionVariables = false;
    settings = lib.pipe flake-file-tree [
      (sundry.vfs.tree.get-relative-to root ./config)
      (sundry.vfs.tree.filter (path: file: sundry.vfs.path.get.ext path == "nix"))
      (sundry.vfs.tree.collapse (path: file: file.expr args))
      sundry.attrs.merge.recursive.no-collision
    ];
    extraConfig = ''
      if (is-terminal --stdin) {
        ^stty intr '^X'
        ^stty susp '^Z'
      }
    '';
  };
}
