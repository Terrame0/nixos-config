{design-tokens, ...}: let
  palette = builtins.mapAttrs (_: color: color."#rrggbb") design-tokens.palette;
in {
  "workbench.colorCustomizations" = {
    "notebook.cellBorderColor" = palette.neutral-800;
    "notebook.selectedCellBackground" = "${palette.neutral-600}50";
  };
}
