# modules/nixos/server/services/crafty.nix
{ ... }:

{
  virtualisation.oci-containers.containers."crafty" = {
    image = "registry.gitlab.com/crafty-controller/crafty-4:latest";
    autoStart = true;
    ports = [
      "8443:8443" # Web 管理画面 (HTTPS)
      "25565:25565" # Minecraft サーバー
    ];
    environment = {
      TZ = "Asia/Tokyo";
    };
    volumes = [
      "/home/ya/docker/crafty/backups:/crafty/backups"
      "/home/ya/docker/crafty/logs:/crafty/logs"
      "/home/ya/docker/crafty/servers:/crafty/servers"
      "/home/ya/docker/crafty/config:/crafty/app/config"
      "/home/ya/docker/crafty/import:/crafty/import"
    ];
  };

  # 管理画面 (8443) は安全な Tailscale 経由のみ許可
  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 8443 ];

  # マイクラポート (25565) は従来通り開放
  networking.firewall.allowedTCPPorts = [ 25565 ];
  networking.firewall.allowedUDPPorts = [ 25565 ];
}
