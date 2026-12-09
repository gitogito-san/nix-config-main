{ pkgs, inputs, ... }:

let
  # 26.11 のバグった strongswan-6.1.0 の代わりに、安定していた古い nixpkgs から strongswan を拝借
  # （flake.nix に nixpkgs-2411 または安定版チャンネルを定義してインポートするか、
  #   あるいは評価エラーにならないよう nixpkgs の別リビジョンから引っ張ります）
  stablePkgs = import (fetchTarball "https://github.com/NixOS/nixpkgs/archive/nixos-24.11.tarz") {
    system = pkgs.stdenv.hostPlatform.system;
  };
in
{
  networking.networkmanager = {
    enable = true;
    plugins = [
      pkgs.networkmanager-l2tp
      # strongswan プラグインも安定版の strongswan に合わせる
      stablePkgs.networkmanager-strongswan
    ];
  };

  services.resolved.enable = true;
  services.xl2tpd.enable = true;

  environment.systemPackages = [
    # 正常に動作する 24.11 版の strongswan バイナリを使う
    stablePkgs.strongswan
    pkgs.xl2tpd
    pkgs.ethtool
  ];

  environment.etc."strongswan.conf".text = "";

  services.tailscale.enable = true;
  networking.firewall.checkReversePath = "loose";
}
