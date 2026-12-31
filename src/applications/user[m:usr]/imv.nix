{design-tokens, ...}: {
  programs.imv = {
    enable = true;
    settings.options = let
      inherit (design-tokens) palette;
    in {
      background = palette.neutral-1000.rrggbb;
    };
  };
}
