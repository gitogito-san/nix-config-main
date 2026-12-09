{ pkgs, ... }:

let
  # 正常に動いていた時期（25.11）の nixpkgs を固定で読み込む
  oldPkgs =
    import
      (fetchTarball {
        url = "https://github.com/NixOS/nixpkgs/archive/refs/tags/25.11.tar.gz";
        # （※もしハッシュエラーが出たら指示に従って書き換えてください）
      })
      {
        system = pkgs.stdenv.hostPlatform.system;
      };
in
{
  networking.networkmanager = {
    enable = true;
    plugins = [
      pkgs.networkmanager-l2tp
      oldPkgs.networkmanager-strongswan # 25.11 版のプラグイン
    ];
  };

  services.resolved.enable = true;
  services.xl2tpd.enable = true;

  environment.systemPackages = [
    oldPkgs.strongswan # 25.11 版の安定した strongswan 本体
    pkgs.xl2tpd
    pkgs.ethtool
  ];

  environment.etc."strongswan.conf".text = "";

  services.tailscale.enable = true;
  networking.firewall.checkReversePath = "loose";
}
