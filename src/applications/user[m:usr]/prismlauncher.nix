{...}: {
  vpn.whitelist = [
    "modrinth.com"
    "curseforge.com"
    "minecraft.net"
    "spark.lucko.me"
    "spark-usercontent.lucko.me"
  ];
  programs.prismlauncher = {
    enable = true;
    # -- the override was needed for diffusion terrain generation mod
    # package = (prismlauncher.override {
    #   additionalLibs = [
    #     cudaPackages.cudatoolkit
    #     cudaPackages.cudnn
    #   ];
    # });
  };
}
