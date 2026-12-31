{
  description = "my nixos config flake";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-compat.url = "github:NixOS/nixpkgs/d176bec6d3f7dc613eb18ae8cec9397610ef826f";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    sundry-flake.url = "github:Terrame0/sundry";
    nuenv = {
      url = "github:philocalyst/nuenv";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    determinate-nix = {
      url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
    };
    nixos-cli = {
      url = "github:nix-community/nixos-cli";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    clanker-skill-index = {
      url = "github:Terrame0/clanker-skill-index";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-cachyos-kernel = {
      # -- do not override nixpkgs input (per their README.md)
      url = "github:xddxdd/nix-cachyos-kernel/release";
    };
    hyprland = {
      # -- do not override nixpkgs input
      # - this breaks version compatibility between hyprland components
      url = "github:hyprwm/Hyprland";
    };
    nix4vscode = {
      url = "github:nix-community/nix4vscode";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        # -- uses nixpkgs-unstable to ensure
        # - compatibility with the latest firefox version
        nixpkgs.follows = "nixpkgs-unstable";
        home-manager.follows = "home-manager";
      };
    };
    microsoft-fonts = {
      url = "github:kugland/nix-ttf-ms-win11-auto";
      # -- stable httpdirfs is broken for the extraction VM, keep unstable
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    vscode-nix-injection = {
      flake = false;
      url = "github:barsikus007/vscode-nix-injection/f367ed0935a21b6850f72dbefcb6550a0fee3bae";
    };
    charton = {
      flake = false;
      url = "github:wangjiawen2013/charton/v0.10.0";
    };
    blackhole-dur = {
      flake = false;
      url = "https://codeberg.org/fairyglade/ly-community/raw/commit/fd85d8584545433520f34fb25584b17280f4c0b9/animations/dur/blackhole-smooth-240x67.dur";
    };
    meadow-wallpaper = {
      flake = false;
      url = "https://w.wallhaven.cc/full/zp/wallhaven-zp5z2w.png";
    };
  };
  outputs = inputs: let
    glob-modules = import ./meta/system-assembly/glob-modules.nix;
    each-host = import ./meta/system-assembly/each-host.nix;
    root = ./.;
  in
    each-host {inherit root inputs;}
    (args @ {
      host,
      inputs,
      design-tokens,
      sundry,
      ...
    }: {
      # -- FIXME a debug output (remove later)
      tokens.${host.name} = design-tokens;
      nixosConfigurations.${host.name} =
        inputs.nixpkgs.lib.nixosSystem
        ({inherit (host) system;} // (glob-modules args));
    });
}
