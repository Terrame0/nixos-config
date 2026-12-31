{
  pkgs-unstable,
  pkgs,
  ...
}: {
  # -- cloud sync backends
  vpn.whitelist = [
    "steamcloud-tyo.s3.dualstack.ap-northeast-1.amazonaws.com"
    "steamcloud-us-east.s3.dualstack.us-east-1.amazonaws.com"
    "steamcloudsweden.blob.core.windows.net"
    "steamcloudams2.blob.core.windows.net"
    "steamcloudlrstyo.blob.core.windows.net"
    "steamcloud-tokyo.storage.googleapis.com"
  ];
  programs.steam = {
    enable = true;
    extraCompatPackages = [
      pkgs-unstable.proton-ge-bin
      pkgs.proton-ge-bin
    ];
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };
}
