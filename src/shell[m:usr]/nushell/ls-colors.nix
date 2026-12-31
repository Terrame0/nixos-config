{lib, ...}: {
  programs.nushell.environmentVariables = let
    colors = {
      white = "0";
      red = "31";
      green = "32";
      yellow = "33";
      blue = "34";
      purple = "35";
      cyan = "36";
    };
    ls-colors = with colors; {
      "rs" = white;
      "fi" = white;
      "di" = cyan;
      "ln" = blue;
      "mh" = cyan;
      "pi" = yellow;
      "so" = purple;
      "bd" = yellow;
      "cd" = yellow;
      "or" = red;
      "mi" = red;
      "su" = red;
      "sg" = yellow;
      "ca" = red;
      "tw" = cyan;
      "ow" = cyan;
      "st" = cyan;
      "ex" = green;
    };
  in {
    LS_COLORS = lib.pipe ls-colors [
      (lib.mapAttrsToList (name: value: "${name}=${value}"))
      (lib.concatStringsSep ":")
    ];
  };
}
