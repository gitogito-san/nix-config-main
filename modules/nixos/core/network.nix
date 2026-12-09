{ pkgs, ... }:

{
  networking.networkmanager = {
    enable = true;
    plugins = [
      pkgs.networkmanager-l2tp
      pkgs.networkmanager-strongswan
    ];
  };

  services.resolved.enable = true;
  services.strongswan.enable = true;
  services.xl2tpd.enable = true;

  environment.systemPackages = [
    pkgs.strongswan
    pkgs.xl2tpd
    pkgs.ethtool
  ];
  environment.etc."strongswan.conf".text = "";

  services.tailscale.enable = true;
  networking.firewall.checkReversePath = "loose";
}
