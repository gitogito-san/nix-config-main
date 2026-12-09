{ config, lib, ... }:
let
  cfg = config.myOS.server;
in
{
  options.myOS.server.enable = lib.mkEnableOption "Headless server base configuration";

  imports = [
    ./network.nix
    ./services/adguard.nix
    ./services/beszel.nix
    ./services/homepage.nix
    ./services/minecraft.nix
    ./services/openssh.nix
    ./services/playit.nix
    ./services/podman.nix
    ./services/samba.nix
    ./services/uptime-kuma.nix
  ];

  config = lib.mkIf cfg.enable {
    # サーバー共通の基盤設定（network.nix の中身は後ほど条件化するか、trigkey専用なのでこのまま）
  };
}
