{
  config,
  host,
  ...
}: {
  route = {
    rules = [
      {action = "sniff";}
      {
        type = "logical";
        mode = "or";
        rules = [{protocol = "dns";} {port = 53;}];
        action = "hijack-dns";
      }
      {
        protocol = "quic";
        action = "reject";
      }
      {
        ip_is_private = true;
        outbound = "direct";
      }
      {
        domain_suffix =
          config.vpn.blacklist
          ++ config.home-manager.users.${host.username}.vpn.blacklist;
        outbound = "direct";
      }
      {
        domain_suffix =
          config.vpn.whitelist
          ++ config.home-manager.users.${host.username}.vpn.whitelist;
        outbound = "proxy";
      }
      {
        # -- elite dangerous game servers
        port = [19364];
        outbound = "proxy";
      }
      {
        rule_set = ["refilter-domains" "refilter-ipsum"];
        outbound = "proxy";
      }
    ];
    final = "direct";
    default_domain_resolver = "local-dns";
    auto_detect_interface = true;
    rule_set = [
      {
        tag = "refilter-domains";
        type = "remote";
        format = "binary";
        url = "https://github.com/1andrevich/Re-filter-lists/releases/latest/download/ruleset-domain-refilter_domains.srs";
      }
      {
        tag = "refilter-ipsum";
        type = "remote";
        format = "binary";
        url = "https://github.com/1andrevich/Re-filter-lists/releases/latest/download/ruleset-ip-refilter_ipsum.srs";
      }
    ];
  };
}
