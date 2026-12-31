{
  pkgs,
  lib,
  inputs,
  ...
}: let
  # -- importing from a flake input is not IFD :)
  mk-rust-package = src: extra:
    pkgs.rustPlatform.buildRustPackage (_: let
      manifest = src + /Cargo.toml;
      lockfile = src + /Cargo.lock;
      inherit ((lib.importTOML manifest).package) name version;
    in
      extra
      // {
        pname = name;
        inherit version src;
        cargoLock.lockFile = lockfile;
        meta.mainProgram = name;
        doCheck = false;
      });
in {
  home.packages = [
    (mk-rust-package inputs.charton {
      # -- actually build the cli frontend
      # - instead of the library
      cargoBuildFlags = ["-p" "charton-cli"];
    })
  ];
}
