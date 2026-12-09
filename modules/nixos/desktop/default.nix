# modules/nixos/desktop/default.nix
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myOS.desktop;
in
{
  options.myOS.desktop.enable = lib.mkEnableOption "Desktop core extras (Bluetooth, Keyring, Ente)";

  config = lib.mkIf cfg.enable {
    nix.settings = {
      substituters = [ "https://hyprland.cachix.org" ];
      trusted-public-keys = [ "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" ];
    };

    security.polkit.enable = true;

    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    services.blueman.enable = true;

    services.gnome.gnome-keyring.enable = true;
    programs.seahorse.enable = true;
    environment.systemPackages = [ pkgs.ente-auth ];
  };
}
