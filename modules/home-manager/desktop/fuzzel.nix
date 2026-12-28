{ pkgs, ... }:
let
  terminal = "${pkgs.foot}/bin/footclient";

  powerMenu = pkgs.writeShellScriptBin "power-menu" ''
    CHOICE=$(printf "󰌾  Lock\n󰤄  Sleep\n󰍃  Logout\n󰜉  Reboot\n⏻  Shutdown" | ${pkgs.fuzzel}/bin/fuzzel --dmenu --prompt="Power > " --lines=5 --width=22)

    case "$CHOICE" in
      *Lock)     ${pkgs.hyprlock}/bin/hyprlock ;;
      *Sleep)    systemctl suspend ;;
      *Logout)   ${pkgs.hyprland}/bin/hyprctl dispatch exit ;;
      *Reboot)   systemctl reboot ;;
      *Shutdown) systemctl poweroff ;;
    esac
  '';
in
{
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        inherit terminal;
        width = 40;
      };
    };
  };

  home.packages = [
    powerMenu
    (pkgs.makeDesktopItem {
      name = "classroom";
      desktopName = "Classroom";
      exec = "firefox https://classroom.google.com/u/2/";
      icon = ./icons/classroom.png;
      categories = [ "Education" ];
    })
    (pkgs.makeDesktopItem {
      name = "webclass";
      desktopName = "WebClass";
      exec = "firefox https://webclass.cdel.uec.ac.jp/webclass/";
      icon = "firefox";
      categories = [ "Education" ];
    })
    (pkgs.makeDesktopItem {
      name = "lms";
      desktopName = "LMS";
      exec = "firefox https://lms.edu.uec.ac.jp/";
      icon = "firefox";
      categories = [ "Education" ];
    })
    (pkgs.makeDesktopItem {
      name = "moodle";
      desktopName = "Moodle";
      exec = "firefox https://joho.g-edu.uec.ac.jp/moodle3/";
      icon = "firefox";
      categories = [ "Education" ];
    })
    (pkgs.makeDesktopItem {
      name = "gemini";
      desktopName = "gemini";
      exec = "firefox https://gemini.google.com";
      icon = ./icons/gemini.png;
      categories = [ "Education" ];
    })
    (pkgs.makeDesktopItem {
      name = "shinycolors";
      desktopName = "shinycolors";
      exec = "firefox https://shinycolors.enza.fun";
      icon = ./icons/shinycolors.svg;
      categories = [ "Game" ];
    })
    (pkgs.makeDesktopItem {
      name = "twitter";
      desktopName = "twitter";
      exec = "firefox https://x.com/home";
      icon = ./icons/twitter.png;
      categories = [ "Network" ];
    })
    (pkgs.makeDesktopItem {
      name = "ticktick";
      desktopName = "ticktick";
      exec = "firefox https://ticktick.com/";
      icon = ./icons/ticktick.png;
      categories = [ "Education" ];
    })
    (pkgs.makeDesktopItem {
      name = "qlcplus-web";
      desktopName = "QLC+ Web UI";
      exec = "env QT_STYLE_OVERRIDE=Fusion qlcplus5 -w";
      icon = "qlcplus";
      categories = [ "AudioVideo" ];
    })
  ];

  xdg.desktopEntries."virt-manager" = {
    name = "Virt-Manager";
    exec = "virt-manager";
    icon = "virt-manager";
    categories = [ "System" ];
  };
}
