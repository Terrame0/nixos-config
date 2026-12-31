{
  root,
  inputs,
}: f:
builtins.foldl' (
  attrs-acc: host: let
    pkgs = import inputs.nixpkgs {inherit (host) system;};
    pkgs-compat = import inputs.nixpkgs-compat {inherit (host) system;};
    pkgs-unstable = import inputs.nixpkgs-unstable {inherit (host) system;};
    inherit (pkgs) lib;
    sundry = import inputs.sundry-flake {
      inherit pkgs;
      config = {
        vfs.tags = {
          lsep = "[";
          rsep = "]";
        };
      };
    };
    flake-file-tree = lib.pipe root [
      sundry.vfs.tree.from-src
      sundry.vfs.tree.load-nix
      sundry.vfs.tree.resolve-tags
    ];
    design-system =
      flake-file-tree.meta.design-system."default.nix".expr
      {inherit sundry lib flake-file-tree;};
    design-tokens = design-system.native-tokens;
    meta-args = {
      inherit host inputs root;
      inherit pkgs pkgs-unstable;
      inherit pkgs-compat;
      inherit sundry lib;
      inherit design-tokens;
      flake-file-tree =
        lib.pipe [
          {"partials[dot:.design-system]" = design-system.partials-file-tree;}
        ] [
          (map sundry.vfs.tree.resolve-tags)
          (lib.foldl sundry.vfs.tree.merge flake-file-tree)
        ];
    };
  in
    sundry.attrs.merge.recursive.no-collision [attrs-acc (f meta-args)]
) {}
(import ./hosts.nix)
