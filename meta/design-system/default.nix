meta-args @ {
  sundry,
  lib,
  flake-file-tree,
  ...
}: let
  load-parts = sub:
    lib.pipe sub [
      (sundry.vfs.tree.collapse
        (path: file:
          file.expr
          (meta-args // {inherit types tokens mk-type is-token mk-partial consumers;})))
      sundry.attrs.merge.recursive.no-collision
    ];
  consumers = ["css" "lua" "qml" "rasi" "scss"];
  ds-file-tree = flake-file-tree.meta.design-system;
  mk-type = ds-file-tree."mk-type.nix".expr (meta-args // {inherit consumers;});
  is-token = ds-file-tree."is-token.nix".expr meta-args;
  mk-partial =
    ds-file-tree."mk-partial.nix".expr (meta-args // {inherit tokens is-token consumers;});
  types = load-parts ds-file-tree."types";
  tokens = load-parts ds-file-tree."tokens";
in {
  partials-file-tree = load-parts ds-file-tree."partials";
  native-tokens =
    sundry.attrs.walk-until is-token
    (path: attrs: attrs.native)
    tokens;
}
