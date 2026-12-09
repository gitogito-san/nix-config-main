{ pkgs, inputs, ... }:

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

  # strongSwan 6系で IKEv1（古いVPN）を有効化するための設定
  environment.etc."strongswan.conf".text = ''
    charon {
      # IKEv1 プラグインを確実にロードする
      load_modular = yes
      plugins {
        include strongswan.d/charon/*.conf
      }
    }

    # グローバル設定で IKEv1 のフォールバックを許可
    config {
      strictrenewal = no
    }
  '';

  # 万が一 strongSwan 側のデフォルトプロファイルで弾かれないようにするための設定
  environment.etc."ipsec.conf".text = ''
    config setup
      uniqueids = no

    conn %default
      ikelifetime=60m
      keylife=20m
      rekeymargin=3m
      keyingtries=1
      keyexchange=ikev1
      authby=secret
  '';

  services.tailscale.enable = true;
  networking.firewall.checkReversePath = "loose";
}
