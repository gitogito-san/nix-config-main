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
  services.xl2tpd.enable = true;

  environment.systemPackages = [
    pkgs.strongswan
    pkgs.xl2tpd
    pkgs.ethtool
  ];

  environment.etc."strongswan.conf".text = "";
  environment.etc."ipsec.secrets".text = "";

  systemd.tmpfiles.rules = [
    "d /etc/ipsec.d 0755 root root -"
  ];

  services.tailscale.enable = true;
  networking.firewall.checkReversePath = "loose";
}
