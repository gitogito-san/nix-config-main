{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/core
    ../../modules/nixos/desktop
    ../../modules/nixos/desktop/sound.nix
    ../../modules/nixos/desktop/thunar.nix
    ../../modules/nixos/desktop/stylix.nix
    ../../modules/nixos/desktop/wm/hyprland
    ../../modules/nixos/desktop/dm/greetd.nix
    ../../modules/nixos/desktop/fonts.nix
    ../../modules/nixos/desktop/addons/fcitx5.nix
    ../../modules/nixos/desktop/lighting.nix
    ../../modules/nixos/gaming/steam.nix
    ../../modules/nixos/hardware/keyboards.nix
    ../../modules/nixos/hardware/power-management.nix
    ../../modules/nixos/hardware/fujitsu-mic.nix
  ];

  networking.hostName = "lifebook";
  myOS.desktop.enable = true;

  environment.systemPackages = [ ];
  hardware.enableAllFirmware = true;

  # *DO NOT CHANGE*
  system.stateVersion = "25.11";
}
