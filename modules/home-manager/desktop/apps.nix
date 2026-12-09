{ pkgs, ... }:

{
  home.packages = [
    pkgs.firefox
    pkgs.google-chrome
    pkgs.equibop
    pkgs.spotify
    pkgs.vial
  ];

  home.sessionVariables = {
    QT_QPA_PLATFORM = "wayland;xcb";
    SDL_VIDEODRIVER = "wayland";
  };

}
