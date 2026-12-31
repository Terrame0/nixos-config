{
  lib,
  pkgs-unstable,
  sundry,
  design-tokens,
  ...
}: let
  inherit (design-tokens) font;
  colors = sundry.attrs.walk-shallow (path: color: color.rrggbb) design-tokens.palette;
in {
  programs.foot = {
    enable = true;

    settings = {
      main = {
        font = "${font.family.mono}:size=14";
        shell = lib.getExe pkgs-unstable.nushell;
        # FIXME make this use tokens
        pad = "8x8";
      };

      scrollback.lines = 10000;

      cursor = {
        style = "beam";
        blink = "no";
      };

      key-bindings = {
        clipboard-copy = "Control+c Control+Cyrillic_es";
        clipboard-paste = "Control+v Control+Cyrillic_em";
      };

      text-bindings."\\x03" = "Control+x Control+Cyrillic_che";

      colors-dark = {
        alpha = 1.0;

        foreground = colors.neutral-0;
        background = colors.neutral-1000;
        selection-foreground = colors.neutral-0;
        selection-background = colors.neutral-800;
        cursor = "${colors.neutral-1000} ${colors.neutral-0}";

        regular0 = colors.neutral-1000;
        regular1 = colors.red;
        regular2 = colors.green;
        regular3 = colors.yellow;
        regular4 = colors.blue;
        regular5 = colors.purple;
        regular6 = colors.aqua;
        regular7 = colors.neutral-0;

        bright0 = colors.neutral-200;
        bright1 = colors.red;
        bright2 = colors.green;
        bright3 = colors.yellow;
        bright4 = colors.blue;
        bright5 = colors.purple;
        bright6 = colors.aqua;
        bright7 = colors.neutral-0;
      };
    };
  };
}
