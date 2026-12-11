{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/core
    ../../modules/nixos/server/network.nix
    ../../modules/nixos/server/services/openssh.nix
    ../../modules/nixos/server/services/adguard.nix
    ../../modules/nixos/server/services/beszel.nix
    ../../modules/nixos/server/services/uptime-kuma.nix
    ../../modules/nixos/server/services/homepage.nix
    ../../modules/nixos/server/services/podman.nix
    ../../modules/nixos/server/services/samba.nix
    ../../modules/nixos/server/services/playit.nix
    ../../modules/nixos/server/services/minecraft.nix
    ../../modules/nixos/server/services/crafty.nix
  ];

  networking.hostName = "trigkey";

  myOS.services.minecraft.enable = false;

  services.getty.autologinUser = "ya";
  environment.systemPackages = [ ];

  # DO NOT CHANGE
  system.stateVersion = "25.11";
}
