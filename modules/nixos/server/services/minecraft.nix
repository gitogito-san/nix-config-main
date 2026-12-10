# modules/nixos/server/services/minecraft.nix
{ config, lib, ... }:
let
  cfg = config.myOS.services.minecraft;
in
{
  options.myOS.services.minecraft.enable = lib.mkEnableOption "Minecraft OCI server";

  config = lib.mkIf cfg.enable {
    virtualisation.oci-containers.containers."minecraft-server" = {
      image = "docker.io/itzg/minecraft-server:java17";
      autoStart = true;
      ports = [
        "25565:25565"
      ];
      environment = {
        EULA = "TRUE";
        TYPE = "AUTO_CURSEFORGE";
        CF_SLUG = "enigmatica9"; # Enigmatica 9 を自動取得
        VERSION = "1.19.2";
        MEMORY = "8G"; # N100に余裕を持たせるなら 8G または 10G
        TZ = "Asia/Tokyo";
        ENABLE_WHITELIST = "TRUE";
        ENFORCE_WHITELIST = "TRUE";
        WHITELIST = "ak_chan,jun_aorta"; # あなたのMC ID
        OPS = "ak_chan";
        MAX_PLAYERS = "2";
        VIEW_DISTANCE = "8"; # Modパックの負荷軽減に最適
      };
      volumes = [
        "/home/ya/docker/minecraft-enigmatica9:/data"
      ];
    };

    networking.firewall.allowedTCPPorts = [ 25565 ];
    networking.firewall.allowedUDPPorts = [ 25565 ];
  };
}
