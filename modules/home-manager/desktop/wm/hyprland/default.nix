{ pkgs, lib, ... }:

let
  terminal = "${pkgs.foot}/bin/footclient";
  jq = "${pkgs.jq}/bin/jq";
  wlPaste = "${pkgs.wl-clipboard}/bin/wl-paste";
  cliphist = "${pkgs.cliphist}/bin/cliphist";

  # Scratchpad
  scratchpadCmd = "${terminal} --app-id=scratchpad";
  toggleTerm = pkgs.writeShellScriptBin "toggle-term" ''
    if ! ${pkgs.hyprland}/bin/hyprctl clients -j | ${jq} -e '.[] | select(.class == "scratchpad")' > /dev/null; then
      ${pkgs.hyprland}/bin/hyprctl dispatch 'hl.dsp.exec_cmd("${scratchpadCmd}")'
    else
      ${pkgs.hyprland}/bin/hyprctl dispatch 'hl.dsp.workspace.toggle_special("scratch")'
    fi
  '';

  # Web Search
  webSearch = pkgs.writeShellScriptBin "web-search" ''
    QUERY=$(${pkgs.zenity}/bin/zenity --entry --title="Google Search" --text=" 検索ワードを入力:" --width=400)
    if [ -z "$QUERY" ]; then
      exit 0
    fi
    URL="https://www.google.com/search?q=$QUERY"
    if ${pkgs.hyprland}/bin/hyprctl clients -j | ${jq} -e '.[] | select(.class == "firefox")' > /dev/null; then
      ${pkgs.hyprland}/bin/hyprctl dispatch 'hl.dsp.focus({ window = "class:^(firefox)$" })'
      nohup firefox --new-tab "$URL" >/dev/null 2>&1 &
    else
      nohup firefox --new-window "$URL" >/dev/null 2>&1 &
    fi
  '';

  hyprlockMedia = pkgs.writeShellScript "hyprlock-media" ''
    STATUS=$(${pkgs.playerctl}/bin/playerctl status 2>/dev/null)
    if [[ "$STATUS" == "Playing" ]]; then
      ${pkgs.playerctl}/bin/playerctl metadata --format '  {{title}} / {{artist}}'
    elif [[ "$STATUS" == "Paused" ]]; then
      ${pkgs.playerctl}/bin/playerctl metadata --format '  <i>{{title}} / {{artist}}</i>'
    else
      echo " "
    fi
  '';

  hyprlockBattery = pkgs.writeShellScript "hyprlock-battery" ''
    CAP=$(${pkgs.coreutils}/bin/cat /sys/class/power_supply/BAT1/capacity 2>/dev/null || echo "0")
    STAT=$(${pkgs.coreutils}/bin/cat /sys/class/power_supply/BAT1/status 2>/dev/null || echo "Unknown")

    if [ "$STAT" = "Charging" ]; then
      echo "󰂄 $CAP%"
    elif [ "$CAP" -le 20 ]; then
      echo "󰂃 $CAP%"
    elif [ "$CAP" -le 50 ]; then
      echo "󰁾 $CAP%"
    else
      echo "󰁹 $CAP%"
    fi
  '';

  # 画面録画スクリプト（SUPER + ALT + Print でトグル）
  recordScreen = pkgs.writeShellScriptBin "record-screen" ''
    if pkill -x wl-screenrec; then
      ${pkgs.libnotify}/bin/notify-send "画面録画" "録画を停止・保存しました" -i video-x-generic
      exit 0
    fi

    mkdir -p "$HOME/Videos"
    FILENAME="$HOME/Videos/record-$(date +%Y-%m-%d_%H-%M-%S).mp4"
    GEOMETRY=$(${pkgs.slurp}/bin/slurp)
    if [ -z "$GEOMETRY" ]; then exit 0; fi

    ${pkgs.libnotify}/bin/notify-send "画面録画" "録画を開始しました（もう一度押して停止）" -i media-record
    ${pkgs.wl-screenrec}/bin/wl-screenrec -g "$GEOMETRY" -f "$FILENAME"
  '';
in
{
  imports = [
    ./binds.nix
    ./rules.nix
  ];

  home.packages = [
    pkgs.networkmanagerapplet
    pkgs.blueman
    pkgs.wayvnc

    pkgs.wl-clipboard
    pkgs.cliphist
    pkgs.grim
    pkgs.slurp
    pkgs.jq
    pkgs.zenity
    (pkgs.tesseract.override {
      enableLanguages = [
        "eng"
        "jpn"
        "jpn_vert"
      ];
    })
    pkgs.translate-shell

    pkgs.brightnessctl
    pkgs.wireplumber
    pkgs.playerctl

    pkgs.hyprpolkitagent
    pkgs.wl-screenrec

    toggleTerm
    webSearch
    recordScreen
  ];

  programs.foot = {
    enable = true;
    server.enable = true;
  };

  programs.hyprlock = {
    enable = true;
    settings = {
      background = lib.mkForce [
        {
          monitor = "";
          path = "screenshot";
          blur_passes = 1;
          blur_size = 4;
        }
      ];
      label = lib.mkForce [
        {
          monitor = "";
          text = "$TIME";
          font_size = 130;
          font_family = "Noto Sans CJK JP Bold";
          position = "80, -80";
          halign = "left";
          valign = "top";
        }
        {
          monitor = "";
          text = "cmd[update:60000] ${pkgs.coreutils}/bin/date +'%Y年 %m月 %d日 (%a)'";
          font_size = 20;
          font_family = "Noto Sans CJK JP";
          position = "95, -300";
          halign = "left";
          valign = "top";
        }
        {
          monitor = "";
          text = "cmd[update:2000] ${hyprlockMedia}";
          font_size = 14;
          font_family = "Noto Sans CJK JP";
          position = "-80, -80";
          halign = "right";
          valign = "top";
        }
        {
          monitor = "";
          text = "cmd[update:5000] ${hyprlockBattery}";
          font_size = 18;
          font_family = "Noto Sans CJK JP";
          position = "-85, 150";
          halign = "right";
          valign = "bottom";
        }
      ];
      input-field = lib.mkForce [
        {
          monitor = "";
          size = "280, 60";
          outline_thickness = 2;
          dots_size = 0.2;
          dots_spacing = 0.3;
          dots_center = true;
          outer_color = "rgba(0, 0, 0, 0)";
          inner_color = "rgba(255, 255, 255, 0.1)";
          font_color = "rgb(200, 200, 200)";
          fade_on_empty = true;
          placeholder_text = "";
          position = "-80, 80";
          halign = "right";
          valign = "bottom";
        }
      ];
    };
  };

  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "pidof hyprlock || ${pkgs.hyprlock}/bin/hyprlock";
        before_sleep_cmd = "${pkgs.systemd}/bin/loginctl lock-session";
        after_sleep_cmd = "${pkgs.hyprland}/bin/hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
      };

      listener = [
        {
          timeout = 290;
          on-timeout = "${pkgs.systemd}/bin/loginctl lock-session";
        }
        {
          timeout = 300;
          on-timeout = "${pkgs.hyprland}/bin/hyprctl dispatch 'hl.dsp.dpms({ action = \"disable\" })'";
          on-resume = "${pkgs.hyprland}/bin/hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
        }
        {
          timeout = 600;
          on-timeout = "${pkgs.systemd}/bin/systemctl suspend";
        }
      ];
    };
  };

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    systemd.enable = true;

    settings = {
      config = {
        general = {
          gaps_in = 4;
          gaps_out = 6;
          border_size = 3;
          resize_on_border = false;
          layout = "dwindle";
          no_focus_fallback = true;
        };

        decoration = {
          rounding = 10;
          active_opacity = 1.0;
          inactive_opacity = 1.0;
          fullscreen_opacity = 1.0;
          blur.enabled = false;
        };

        animations.enabled = true;

        input = {
          kb_layout = "jp";
          repeat_rate = 40;
          repeat_delay = 250;
          touchpad = {
            natural_scroll = true;
            drag_lock = true;
            disable_while_typing = true;
          };
        };

        gestures = {
          workspace_swipe_distance = 300;
          workspace_swipe_invert = true;
        };
      };
    };

    extraConfig = ''
      -- Monitors & Workspaces (nwg-displays)
      pcall(dofile, os.getenv("HOME") .. "/.config/hypr/monitors.lua")
      pcall(dofile, os.getenv("HOME") .. "/.config/hypr/workspaces.lua")
      hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

      -- Default Workspaces
      hl.workspace_rule({ workspace = "1", monitor = "eDP-1", persistent = true, default = true })
      hl.workspace_rule({ workspace = "2", monitor = "DP-1", persistent = true, default = true })
      hl.workspace_rule({ workspace = "3", monitor = "HDMI-A-1", persistent = true, default = true })
      hl.workspace_rule({ workspace = "4", monitor = "DP-2", persistent = true, default = true })

      -- Autostart
      hl.on("hyprland.start", function()
        hl.exec_cmd("fcitx5 -d --disable notificationitem")
        hl.exec_cmd("${pkgs.networkmanagerapplet}/bin/nm-applet --indicator")
        hl.exec_cmd("${pkgs.blueman}/bin/blueman-applet")
        hl.exec_cmd("mkdir -p $HOME/Pictures/Screenshots")
        hl.exec_cmd("${wlPaste} --type text --watch ${cliphist} store")
        hl.exec_cmd("${wlPaste} --type image --watch ${cliphist} store")
        hl.exec_cmd("systemctl --user start hyprpolkitagent || ${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent")
      end)
    '';
  };
}
