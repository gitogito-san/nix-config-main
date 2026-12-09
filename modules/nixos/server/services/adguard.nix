_:

{
  services.adguardhome = {
    enable = true;
    openFirewall = true;
  };

  services.resolved.settings.Resolve.DNSStubListener = "no";

  networking.firewall = {
    allowedTCPPorts = [ 53 ];
    allowedUDPPorts = [ 53 ];
  };
}
