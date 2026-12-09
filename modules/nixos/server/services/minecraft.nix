{ config, lib, ... }:
let
  cfg = config.myOS.services.minecraft;
in
{
  options.myOS.services.minecraft.enable = lib.mkEnableOption "Minecraft OCI server";

  config = lib.mkIf cfg.enable {
    virtualisation.oci-containers.containers."minecraft-server" = {
      image = "itzg/minecraft-server:java21";
      autoStart = false;
      ports = [ "25565:25565" ];
      environment = {
        EULA = "TRUE";
        TZ = "Asia/Tokyo";
        MEMORY = "8G";
        # TODO: 新しい Mod パックに合わせて TYPE / VERSION 等を設定
      };
      volumes = [
        "/home/ya/docker/minecraft:/data"
      ];
    };

    networking.firewall = {
      allowedTCPPorts = [ 25565 ];
      allowedUDPPorts = [ 25565 ];
    };
  };
}
