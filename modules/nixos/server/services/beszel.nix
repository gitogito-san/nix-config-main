_:

{
  services.beszel.hub = {
    enable = true;
    host = "0.0.0.0";
    port = 8090;
  };

  # 初回セットアップ手順:
  # 1. http://100.90.113.106:8090 にアクセスして管理者アカウントを作成
  # 2. 「Add System」から公開鍵(KEY)を取得
  # 3. 取得後、下の agent 設定を有効化 (TOKEN/KEY は agenix 推奨)
  # services.beszel.agent = {
  #   enable = true;
  #   environment = {
  #     PORT = "45876";
  #     KEY = "ssh-ed25519 ...";
  #   };
  # };

  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 8090 ];
}
