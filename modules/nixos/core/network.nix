{ pkgs, inputs, ... }:

let
  oldPkgs = inputs.nixpkgs-2511.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  networking.networkmanager = {
    enable = true;
    plugins = [
      oldPkgs.networkmanager-l2tp
      oldPkgs.networkmanager-strongswan
    ];
  };

  services.resolved.enable = true;
  services.xl2tpd.enable = true;

  environment.systemPackages = [
    oldPkgs.strongswan
    pkgs.xl2tpd
    pkgs.ethtool
  ];

  # NetworkManager-l2tp が参照する ipsec コマンドを古い方にエイリアス / パス通し
  environment.sessionVariables.IPSEC = "${oldPkgs.strongswan}/bin/ipsec";

  environment.etc."strongswan.conf".text = "";

  services.tailscale.enable = true;
  networking.firewall.checkReversePath = "loose";
}
