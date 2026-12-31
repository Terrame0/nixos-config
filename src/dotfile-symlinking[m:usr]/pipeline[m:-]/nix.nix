args @ {
  sundry,
  lib,
  pkgs,
  host,
  ...
}: {
  evaluated-nix-dotfiles = {
    deps = ["dotfile-sources"];
    transform = prev:
      lib.pipe prev.dotfile-sources [
        (sundry.vfs.tree.filter (path: file: sundry.vfs.path.get.ext path == "nix"))
        (sundry.vfs.tree.walk (path: file: file // {expr = file.expr args;}))
      ];
  };

  converted-nix-dotfiles = {
    deps = ["evaluated-nix-dotfiles"];
    transform = prev: let
      mk-gen = name: (pkgs.formats.${name} {}).generate;
      generator-map = {
        "json" = mk-gen "json";
        "ini" = mk-gen "ini";
        "yaml" = mk-gen "yaml";
        "toml" = mk-gen "toml";
      };
    in
      lib.pipe prev.evaluated-nix-dotfiles [
        (sundry.vfs.tree.filter (path: file: sundry.vfs.path.get.ext path == "nix"))
        (sundry.vfs.tree.select-by-tag (_: with _; tag {"mk" = lib.attrNames generator-map;}))
        (sundry.vfs.tree.reform (
          path: file: let
            tag-value = (sundry.attrs.merge.concat file.tag-list)."mk";
            generator-function = generator-map.${tag-value};
            new-path = sundry.vfs.path.set.ext tag-value path;
          in {
            path = new-path;
            value =
              sundry.vfs.file.overwrite file
              (sundry.vfs.file.from-src
                (generator-function
                  (sundry.vfs.path.get.basename new-path)
                  file.expr));
          }
        ))
      ];
  };
}
