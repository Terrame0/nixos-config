{
  inputs,
  sundry,
  ...
}: {
  imports = [inputs.determinate-nix.nixosModules.default];
  environment.variables."DETSYS_IDS_TELEMETRY" = "disabled";
  vpn.whitelist = [
    "flakehub.com"
    "cache.nixos.org"
    "attic.xuyh0120.win"
    "install.determinate.systems"
    "cache.lantian.pub"
    "cachix.org"
    "extranix.com"
    "nixos.org"
    "nix.dev"
  ];
  nix = {
    # FIXME
    # -- this will break when non-flake inputs are introduced
    # - maybe use only a select few?
    nixPath =
      sundry.attrs.collapse-shallow
      (path: input: let
        name = sundry.list.at 0 path;
      in "${name}=flake:${name}")
      inputs;
    registry =
      sundry.attrs.walk-shallow
      (path: input: {flake = input;})
      inputs;
    gc = {
      automatic = true;
      persistent = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
    optimise = {
      automatic = true;
      persistent = true;
      dates = "weekly";
    };
    settings = {
      allow-import-from-derivation = false;
      keep-derivations = true;
      keep-going = true;
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      connect-timeout = 20;
      stalled-download-timeout = 300;
      tarball-ttl = 136 * 365 * 24 * 60 * 60;
      # -- HTTP/2 framing errors on the caches here are retried from offset
      # - HTTP/1.1 has no framing layer, so it avoids them
      http2 = false;
      always-allow-substitutes = false;
      extra-substituters = [
        # FIXME
        # "https://noctalia.cachix.org" # -- noctalia (doesn't work)
        "https://watersucks.cachix.org" # -- nixos cli
        "https://cache.lantian.pub/lantian" # -- cachyos kernels
        "https://install.determinate.systems" # -- determinate nix
        "https://hyprland.cachix.org" # -- hyprland
        "https://numtide.cachix.org" # -- numtide stuff
      ];
      extra-trusted-public-keys = [
        # "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        "watersucks.cachix.org-1:6gadPC5R8iLWQ3EUtfu3GFrVY7X6I4Fwz/ihW25Jbv8="
        "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
        "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
        "numtide.cachix.org-1:2ps1kLBUWjxIneOy1Ik6cQjb41X0iXVXeHigGmycPPE="
      ];
    };
  };
}
