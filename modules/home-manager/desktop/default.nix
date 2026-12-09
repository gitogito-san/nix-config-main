{ ... }:

{
  imports = [
    ./apps.nix
    ./cursor.nix
    ./displays.nix
    ./fuzzel.nix
    ./ipad-screen.nix
    ./media.nix
    ./notification.nix
    ./satty.nix
    ./thunar.nix
    ./waybar.nix
    ./wm/hyprland
  ];

  # 夜間ブルーライトカット（日没〜日の出で自動調整）
  services.wlsunset = {
    enable = true;
    latitude = "35.65";
    longitude = "139.54";
    temperature = {
      day = 6500;
      night = 4000;
    };
  };
}
