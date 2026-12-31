{
  lib,
  pkgs,
  config,
  ...
}: {
  options.programs.wine = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to enable wine.";
    };
    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.wineWow64Packages.stable;
      defaultText = lib.literalExpression "pkgs.wineWow64Packages.stable";
      description = "Wine package to install.";
    };
  };
  config.home.packages =
    lib.mkIf config.programs.wine.enable
    [config.programs.wine.package];
}
