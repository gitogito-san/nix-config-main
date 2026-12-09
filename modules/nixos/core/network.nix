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
      load_modular = yes
      # プラグインが不足して弾かれないよう、主要な暗号・認証モジュールを強制読み込み
      plugins {
        include strongswan.d/charon/*.conf
        aes {
          load = yes
        }
        sha1 {
          load = yes
        }
        sha2 {
          load = yes
        }
        hmac {
          load = yes
        }
        nonce {
          load = yes
        }
        xauth {
          load = yes
        }
        addrblock {
          load = yes
        }
      }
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
