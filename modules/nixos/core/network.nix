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

  # 強スワンに古い VPN ゲートウェイとの互換性（IKEv1 / 弱いアルゴリズム）を強制許可
  environment.etc."strongswan.conf".text = ''
    charon {
      load_modular = yes
      plugins {
        include strongswan.d/charon/*.conf
      }
    }
    charon-nm {
      # 互換性重視の設定
      dnssec-validation = no
    }
  '';

  # 強スワン自体のモジュール設定でアグレッシブモード等を許可するカスタム conf
  environment.etc."swanctl/swanctl.conf".text = "";

  services.tailscale.enable = true;
  networking.firewall.checkReversePath = "loose";
}
