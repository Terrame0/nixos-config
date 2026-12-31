{lib, ...}: {
  options.vpn.whitelist = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [];
    description = "A list of all domains proxied by sing-box, matched by domain suffix.";
  };
  options.vpn.blacklist = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [];
    description = "A list of domains excluded from the proxy and routed directly, matched by domain suffix.";
  };
}
