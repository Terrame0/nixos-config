{
  sundry,
  lib,
  mk-type,
  ...
}: {
  color = let
    to-rgba = lib.flip lib.pipe [
      (color: offset: lib.substring (offset * 2 + 1) 2 color)
      (lib.forEach (sundry.range [4]))
      (sundry.list.zip-to-attrs ["rr" "gg" "bb" "aa"])
    ];
  in
    mk-type {
      name = "color";
      value-check = value:
        lib.isString value
        && lib.match "#[0-9a-fA-F]{8}" value != null;
      native-repr = value:
        lib.pipe value [
          to-rgba
          lib.attrsToList
          (components:
            lib.concatMap
            (n: sundry.list.permutations n components) [3 4])
          (sundry.list.product [
            (lib.attrsToList {"" = "";})
            (lib.attrsToList {"#" = "#";})
          ])
          (map lib.concatLists)
          (map (lib.foldl (acc: attrs: {
              name = acc.name + attrs.name;
              value = acc.value + attrs.value;
            }) {
              name = "";
              value = "";
            }))
          lib.listToAttrs
        ];
      consumer-repr = value: let
        rgba = to-rgba value;
        inherit (rgba) rr gg bb aa;
      in {
        css = "#${sundry.str.join [rr gg bb aa]}";
        scss = "#${sundry.str.join [rr gg bb aa]}";
        qml = "\"#${sundry.str.join [aa rr gg bb]}\""; # -- ordering matters!
        lua = "\"#${sundry.str.join [rr gg bb aa]}\"";
        rasi = "#${sundry.str.join [rr gg bb aa]}";
      };
    };
}
