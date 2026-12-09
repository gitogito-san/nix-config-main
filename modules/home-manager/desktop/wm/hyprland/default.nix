{ pkgs, ... }:

let
  terminal = "${pkgs.foot}/bin/footclient";
  menu = "${pkgs.fuzzel}/bin/fuzzel";
  fileManager = "${pkgs.thunar}/bin/thunar";
  lock = "${pkgs.hyprlock}/bin/hyprlock";

  # Tools
  jq = "${pkgs.jq}/bin/jq";
  grim = "${pkgs.grim}/bin/grim";
  slurp = "${pkgs.slurp}/bin/slurp";
  wlCopy = "${pkgs.wl-clipboard}/bin/wl-copy";
  wlPaste = "${pkgs.wl-clipboard}/bin/wl-paste";
  cliphist = "${pkgs.cliphist}/bin/cliphist";
  zenity = "${pkgs.zenity}/bin/zenity";

  # Audio / Hardware
  wpctl = "${pkgs.wireplumber}/bin/wpctl";
  brightnessctl = "${pkgs.brightnessctl}/bin/brightnessctl";

  # Screenshot
  screenshotActive = pkgs.writeShellScript "screenshot-active" ''
    GEOMETRY=$(${pkgs.hyprland}/bin/hyprctl activewindow -j | ${jq} -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')
    mkdir -p "$HOME/Pictures/Screenshots"
    FILEPATH=$(${zenity} --file-selection --save --confirm-overwrite --filename="$HOME/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S)_active.png")
    if [ -n "$FILEPATH" ]; then
      sleep 0.5
      ${grim} -g "$GEOMETRY" "$FILEPATH"
    fi
  '';
  screenshotAll = pkgs.writeShellScript "screenshot-all" ''
    mkdir -p "$HOME/Pictures/Screenshots"
    FILEPATH=$(${zenity} --file-selection --save --confirm-overwrite --filename="$HOME/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S)_all.png")
    if [ -n "$FILEPATH" ]; then
      sleep 0.5
      ${grim} "$FILEPATH"
    fi
  '';
  ocrCopyTranslate = pkgs.writeShellScript "ocr-copy-translate" ''
    ${grim} -g "$(${slurp})" /tmp/ocr_target.png
    if [ ! -f /tmp/ocr_target.png ]; then exit 0; fi
    TEXT=$(${pkgs.tesseract}/bin/tesseract /tmp/ocr_target.png stdout -l eng --psm 6 quiet)
    if ping -q -c 1 -W 1 8.8.8.8 >/dev/null 2>&1; then
      TRANS=$(${pkgs.translate-shell}/bin/trans -b -t ja "$TEXT")
    else
      TRANS="[※ オフラインのため翻訳処理をスキップしました]"
    fi
    echo "$TEXT" | ${wlCopy}
    echo -e "【原文】\n$TEXT\n\n【翻訳】\n$TRANS" | ${zenity} --text-info --title="OCR & 翻訳結果" --width=600 --height=400
    rm /tmp/ocr_target.png
  '';

  # scratchpad
  scratchpadCmd = "${terminal} --app-id=scratchpad";
  toggleTerm = pkgs.writeShellScriptBin "toggle-term" ''
    if ! ${pkgs.hyprland}/bin/hyprctl clients -j | ${jq} -e '.[] | select(.class == "scratchpad")' > /dev/null; then
      ${pkgs.hyprland}/bin/hyprctl dispatch 'hl.dsp.exec_cmd("${scratchpadCmd}")'
    else
      ${pkgs.hyprland}/bin/hyprctl dispatch 'hl.dsp.workspace.toggle_special("scratch")'
    fi
  '';

  # web search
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
in

{
  # packages
  home.packages = [
    pkgs.networkmanagerapplet
    pkgs.wlogout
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

    toggleTerm
    webSearch
  ];

  programs.foot = {
    enable = true;
    server.enable = true;
  };

  programs.hyprlock = {
    enable = true;
    settings = {
      background = pkgs.lib.mkForce [
        {
          monitor = "";
          path = "screenshot";
          blur_passes = 3;
          blur_size = 8;
        }
      ];
      label = pkgs.lib.mkForce [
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
      input-field = pkgs.lib.mkForce [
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

  # lock password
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

  # Hyprland
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    systemd = {
      enable = true;
    };
    plugins = [
      # inputs.hyprspace.packages.${pkgs.system}.default
      # inputs.hyprsplit.packages.${pkgs.system}.default
    ];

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
          blur = {
            enabled = false;
          };
        };

        animations = {
          enabled = true;
        };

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
      local mainMod = "SUPER"
      local terminal = "${terminal}"
      local menu = "${menu} --hide-before-typing --lines 3 --width 40"

      -- Monitors
      pcall(dofile, os.getenv("HOME") .. "/.config/hypr/monitors.lua")
      hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

      -- Workspaces
      hl.workspace_rule({ workspace = "1", monitor = "eDP-1", persistent = true, default = true })
      hl.workspace_rule({ workspace = "2", monitor = "DP-1", persistent = true, default = true })
      hl.workspace_rule({ workspace = "3", monitor = "HDMI-A-1", persistent = true, default = true })
      hl.workspace_rule({ workspace = "4", monitor = "DP-2", persistent = true, default = true })

      -- Autostart
      hl.on("hyprland.start", function()
        hl.exec_cmd("awww-daemon")
        hl.exec_cmd("fcitx5 -d --disable notificationitem")
        hl.exec_cmd("${pkgs.networkmanagerapplet}/bin/nm-applet --indicator")
        hl.exec_cmd("${pkgs.blueman}/bin/blueman-applet")
        hl.exec_cmd("mkdir -p $HOME/Pictures/Screenshots")
        hl.exec_cmd("${wlPaste} --type text --watch ${cliphist} store")
        hl.exec_cmd("${wlPaste} --type image --watch ${cliphist} store")
        hl.exec_cmd("valent --gapplication-service")
      end)

      -- Animations
      hl.curve("md3_decel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
      hl.curve("workspace_curve", { type = "bezier", points = { { 0.17, 0.84 }, { 0.44, 1 } } })
      hl.curve("overshoot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.1 } } })

      hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "md3_decel", style = "popin 60%" })
      hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
      hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "md3_decel" })
      hl.animation({ leaf = "workspaces", enabled = true, speed = 2.5, bezier = "workspace_curve", style = "slide" })
      hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "md3_decel", style = "fade" })

      -- Gestures
      hl.gesture({ fingers = 3, direction = "left", action = function() hl.dispatch(hl.dsp.focus({ workspace = "e+1" })) end })
      hl.gesture({ fingers = 3, direction = "right", action = function() hl.dispatch(hl.dsp.focus({ workspace = "e-1" })) end })
      hl.gesture({ fingers = 3, direction = "up", action = "fullscreen", mode = "maximize" })
      hl.gesture({ fingers = 3, direction = "down", action = "float" })
      -- hyprexpo プラグインを有効化している場合のみ:
      -- hl.gesture({ fingers = 3, direction = "pinchin", action = function() hl.plugin.hyprexpo.toggle() end })
      -- hl.gesture({ fingers = 3, direction = "pinchout", action = function() hl.plugin.hyprexpo.toggle() end })

      hl.gesture({ fingers = 4, direction = "left", action = function() hl.dispatch(hl.dsp.window.move({ monitor = "left" })) end })
      hl.gesture({ fingers = 4, direction = "right", action = function() hl.dispatch(hl.dsp.window.move({ monitor = "right" })) end })
      hl.gesture({ fingers = 4, direction = "up", action = function() hl.dispatch(hl.dsp.window.move({ workspace = "special:magic", follow = false })) end })
      hl.gesture({ fingers = 4, direction = "down", action = function() hl.dispatch(hl.dsp.workspace.toggle_special("magic")) end })

      -- Per-device input
      local us_keyboards = {
        "foostan-corne-v4",
        "foostan-corne-v4-keyboard",
        "-------gaming-keyboard",
        "-------gaming-keyboard-1",
        "x65pro-he-keyboard",
        "x65pro-he-1-keyboard",
        "x65pro-he-2-keyboard",
        "x65pro-he-3-keyboard",
      }
      for _, dev in ipairs(us_keyboards) do
        hl.device({ name = dev, kb_layout = "us" })
      end

      -- Window rules
      for _, cls in ipairs({
        "^(org.pulseaudio.pavucontrol)$",
        "^(xdg-desktop-portal-gtk)$",
        "^(.blueman-manager-wrapped)$",
      }) do
        hl.window_rule({
          match = { class = cls },
          float = true,
          center = true,
        })
      end

      hl.window_rule({
        match = { class = "^(scratchpad)$" },
        float = true,
        workspace = "special:scratch",
        center = true,
        size = "70% 50%",
        no_shadow = true,
        dim_around = true,
        animation = "slide",
      })

      -- Binds
      hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("${brightnessctl} set 5%+"))
      hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("${brightnessctl} set 5%-"))

      hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
      hl.bind(mainMod .. " + SHIFT + Return", hl.dsp.exec_cmd("${toggleTerm}/bin/toggle-term"))
      hl.bind(mainMod .. " + Q", hl.dsp.window.close())
      hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("${fileManager}"))
      hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
      hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("${webSearch}/bin/web-search"))
      hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("${pkgs.wlogout}/bin/wlogout"))
      hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("${lock}"))
      hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("${cliphist} list | ${menu} -d -w 80% | ${cliphist} decode | ${wlCopy}"))
      hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exit())
      hl.bind(mainMod .. " + SHIFT + P", function()
        hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
      end)

      hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
      hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
      hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
      hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

      hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left" }))
      hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
      hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up" }))
      hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down" }))

      for i = 1, 10 do
        local key = tostring(i % 10)
        local ws = tostring(i)
        hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = ws }))
        hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = ws }))
      end

      -- Screenshot
      hl.bind("Print", hl.dsp.exec_cmd("${screenshotActive}"))
      hl.bind("SHIFT + Print", hl.dsp.exec_cmd("${screenshotAll}"))
      hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd([[${pkgs.grim}/bin/grim -g "$(${pkgs.slurp}/bin/slurp)" - | ${pkgs.wl-clipboard}/bin/wl-copy]]))
      hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd("${ocrCopyTranslate}"))

      -- Window state
      hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
      hl.bind(mainMod .. " + space", hl.dsp.window.float({ action = "toggle" }))

      -- Resize
      hl.bind(mainMod .. " + CTRL + left", hl.dsp.window.resize({ x = -40, y = 0, relative = true }))
      hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.resize({ x = 40, y = 0, relative = true }))
      hl.bind(mainMod .. " + CTRL + up", hl.dsp.window.resize({ x = 0, y = -40, relative = true }))
      hl.bind(mainMod .. " + CTRL + down", hl.dsp.window.resize({ x = 0, y = 40, relative = true }))

      hl.bind("XF86PowerOff", hl.dsp.exec_cmd("${pkgs.wlogout}/bin/wlogout"))

      -- Repeating (binde)
      hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true })
      hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeating = true })

      -- Locked (bindl)
      hl.bind("XF86AudioMute", hl.dsp.exec_cmd("${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
      hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
      hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("${pkgs.playerctl}/bin/playerctl play-pause"), { locked = true })
      hl.bind("XF86AudioStop", hl.dsp.exec_cmd("${pkgs.playerctl}/bin/playerctl stop"), { locked = true })
      hl.bind("XF86AudioNext", hl.dsp.exec_cmd("${pkgs.playerctl}/bin/playerctl next"), { locked = true })
      hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("${pkgs.playerctl}/bin/playerctl previous"), { locked = true })

      -- Mouse (bindm)
      hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
      hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
    '';
  };
  #     settings = {
  #       "$mainMod" = "SUPER";
  #       "$terminal" = terminal;
  #       "$menu" = "${menu} --hide-before-typing --lines 3 --width 40";

  #       source = "~/.config/hypr/monitors.conf";

  #       monitor = ", preferred, auto, 1"; # 保険

  #       workspace = [
  #         "1, monitor:eDP-1, persistent:true, default:true"
  #         "2, monitor:DP-1, persistent:true, default:true"
  #         "3, monitor:HDMI-A-1, persistent:true, default:true"
  #         "4, monitor:DP-2, persistent:true, default:true"
  #       ];

  #       exec-once = [
  #         "awww-daemon"
  #         "fcitx5 -d --disable notificationitem"
  #         "${pkgs.networkmanagerapplet}/bin/nm-applet --indicator"
  #         "${pkgs.blueman}/bin/blueman-applet"
  #         "mkdir -p $HOME/Pictures/Screenshots"
  #         "${wlPaste} --type text --watch ${cliphist} store"
  #         "${wlPaste} --type image --watch ${cliphist} store"
  #         "valent --gapplication-service"
  #       ];

  #       # env variables
  #       env = [ ];

  #       # General
  #       general = {
  #         gaps_in = 4;
  #         gaps_out = 6;
  #         border_size = 3;
  #         resize_on_border = false;
  #         layout = "dwindle";
  #         no_focus_fallback = true;
  #       };

  #       # Decoration
  #       decoration = {
  #         rounding = 10;
  #         active_opacity = 1.0;
  #         inactive_opacity = 1.0;
  #         fullscreen_opacity = 1.0;
  #         blur = {
  #           enabled = false;
  #         };
  #       };
  #       animations = {
  #         enabled = true;
  #         bezier = [
  #           "md3_decel, 0.05, 0.7, 0.1, 1"
  #           "workspace_curve, 0.17, 0.84, 0.44, 1"
  #           "overshoot, 0.05, 0.9, 0.1, 1.1"
  #         ];
  #         animation = [
  #           "windows, 1, 3, md3_decel, popin 60%"
  #           "border, 1, 10, default"
  #           "fade, 1, 3, md3_decel"
  #           "workspaces, 1, 2.5, workspace_curve, slide"
  #           "specialWorkspace, 1, 3, md3_decel, fade"
  #         ];
  #       };

  #       # input
  #       input = {
  #         kb_layout = "jp";
  #         repeat_rate = 40;
  #         repeat_delay = 250;
  #         touchpad = {
  #           natural_scroll = true;
  #           drag_lock = true;
  #           disable_while_typing = true;
  #         };
  #       };

  #       gestures = {
  #         gesture = [
  #           "3, left, dispatcher, workspace, e+1"
  #           "3, right, dispatcher, workspace, e-1"
  #           "3, up, dispatcher, fullscreen, 1"
  #           "3, down, dispatcher, togglefloating"
  #           "3, pinchin, dispatcher, hyprexpo:expo, toggle"
  #           "3, pinchout, dispatcher, hyprexpo:expo, toggle"

  #           "4, left, dispatcher, movewindow, mon:l"
  #           "4, right, dispatcher, movewindow, mon:r"
  #           "4, up, dispatcher, movetoworkspacesilent, special:magic"
  #           "4, down, dispatcher, togglespecialworkspace, magic"
  #         ];
  #         workspace_swipe_distance = 300;
  #         workspace_swipe_invert = true;
  #       };

  #       device = [
  #         {
  #           name = "foostan-corne-v4";
  #           kb_layout = "us";
  #         }
  #         {
  #           name = "foostan-corne-v4-keyboard";
  #           kb_layout = "us";
  #         }
  #         {
  #           name = "-------gaming-keyboard";
  #           kb_layout = "us";
  #         }
  #         {
  #           name = "-------gaming-keyboard-1";
  #           kb_layout = "us";
  #         }
  #         {
  #           name = "x65pro-he-keyboard";
  #           kb_layout = "us";
  #         }
  #         {
  #           name = "x65pro-he-1-keyboard";
  #           kb_layout = "us";
  #         }
  #         {
  #           name = "x65pro-he-2-keyboard";
  #           kb_layout = "us";
  #         }
  #         {
  #           name = "x65pro-he-3-keyboard";
  #           kb_layout = "us";
  #         }
  #       ];

  #       # winwindowrule
  #       windowrule = [
  #         "match:class ^(org.pulseaudio.pavucontrol)$, float 1"
  #         "match:class ^(xdg-desktop-portal-gtk)$, float 1"
  #         "match:class ^(.blueman-manager-wrapped)$, float 1"

  #         "match:class ^(org.pulseaudio.pavucontrol)$, center 1"
  #         "match:class ^(xdg-desktop-portal-gtk)$, center 1"
  #         "match:class ^(.blueman-manager-wrapped)$, center 1"

  #         "match:class ^(scratchpad)$, float 1"
  #         "match:class ^(scratchpad)$, workspace special:scratch"
  #         "match:class ^(scratchpad)$, center 1"
  #         "match:class ^(scratchpad)$, size 70% 50%"

  #         # "match:class ^(scratchpad)$, no_border on"
  #         "match:class ^(scratchpad)$, no_shadow 1"
  #         "match:class ^(scratchpad)$, dim_around 1"

  #         "match:class ^(scratchpad)$, animation slide"
  #       ];

  #       # bind
  #       bind = [
  #         ", XF86MonBrightnessUp, exec, ${brightnessctl} set 5%+"
  #         ", XF86MonBrightnessDown, exec, ${brightnessctl} set 5%-"

  #         "$mainMod, RETURN, exec, $terminal"
  #         "$mainMod SHIFT, Return, exec, ${toggleTerm}/bin/toggle-term"
  #         "$mainMod, Q, killactive,"
  #         "$mainMod, T, exec, ${fileManager}"
  #         "$mainMod, R, exec, $menu"
  #         "$mainMod, S, exec, ${webSearch}/bin/web-search"
  #         "$mainMod, E, exec, ${pkgs.wlogout}/bin/wlogout"
  #         "$mainMod, L, exec, ${lock}"
  #         "$mainMod, V, exec, ${cliphist} list | ${menu} -d -w 80% | ${cliphist} decode | ${wlCopy}"
  #         "$mainMod SHIFT, M, exit,"
  #         "$mainMod SHIFT, P, exec, ${pkgs.hyprland}/bin/hyprctl keyword monitor ',preferred,auto,1'"

  #         "$mainMod, left, movefocus, l"
  #         "$mainMod, right, movefocus, r"
  #         "$mainMod, up, movefocus, u"
  #         "$mainMod, down, movefocus, d"

  #         "$mainMod SHIFT, left, movewindow, l"
  #         "$mainMod SHIFT, right, movewindow, r"
  #         "$mainMod SHIFT, up, movewindow, u"
  #         "$mainMod SHIFT, down, movewindow, d"

  #         "$mainMod, 1, workspace, 1"
  #         "$mainMod, 2, workspace, 2"
  #         "$mainMod, 3, workspace, 3"
  #         "$mainMod, 4, workspace, 4"
  #         "$mainMod, 5, workspace, 5"
  #         "$mainMod, 6, workspace, 6"
  #         "$mainMod, 7, workspace, 7"
  #         "$mainMod, 8, workspace, 8"
  #         "$mainMod, 9, workspace, 9"
  #         "$mainMod, 0, workspace, 10"

  #         "$mainMod SHIFT, 1, movetoworkspace, 1"
  #         "$mainMod SHIFT, 2, movetoworkspace, 2"
  #         "$mainMod SHIFT, 3, movetoworkspace, 3"
  #         "$mainMod SHIFT, 4, movetoworkspace, 4"
  #         "$mainMod SHIFT, 5, movetoworkspace, 5"
  #         "$mainMod SHIFT, 6, movetoworkspace, 6"
  #         "$mainMod SHIFT, 7, movetoworkspace, 7"
  #         "$mainMod SHIFT, 8, movetoworkspace, 8"
  #         "$mainMod SHIFT, 9, movetoworkspace, 9"
  #         "$mainMod SHIFT, 0, movetoworkspace, 10"

  #         # screenshot
  #         ", Print, exec, ${screenshotActive}"
  #         "SHIFT, Print, exec, ${screenshotAll}"
  #         "$mainMod, Print, exec, ${pkgs.grim}/bin/grim -g \"$(${pkgs.slurp}/bin/slurp)\" - | ${pkgs.wl-clipboard}/bin/wl-copy"
  #         "$mainMod SHIFT, Print, exec, ${ocrCopyTranslate}"

  #         # window change rule
  #         "$mainMod, F, fullscreen"
  #         "$mainMod, space, togglefloating"

  #         # resize
  #         "$mainMod CTRL, left, resizeactive, -40 0"
  #         "$mainMod CTRL, right, resizeactive, 40 0"
  #         "$mainMod CTRL, up, resizeactive, 0 -40"
  #         "$mainMod CTRL, down, resizeactive, 0 40"

  #         ", XF86PowerOff, exec, ${pkgs.wlogout}/bin/wlogout"
  #       ];

  #       # binde
  #       binde = [
  #         ", XF86AudioRaiseVolume, exec, ${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%+"
  #         ", XF86AudioLowerVolume, exec, ${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%-"
  #       ];

  #       # bindl
  #       bindl = [
  #         ", XF86AudioMute, exec, ${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle"
  #         ", XF86AudioMicMute, exec, ${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
  #         ", XF86AudioPlay, exec, ${pkgs.playerctl}/bin/playerctl play-pause"
  #         ", XF86AudioStop, exec, ${pkgs.playerctl}/bin/playerctl stop"
  #         ", XF86AudioNext, exec, ${pkgs.playerctl}/bin/playerctl next"
  #         ", XF86AudioPrev, exec, ${pkgs.playerctl}/bin/playerctl previous"
  #       ];

  #       # bindm
  #       bindm = [
  #         "$mainMod, mouse:272, movewindow"
  #         "$mainMod, mouse:273, resizewindow"
  #       ];
  #     };
  #   };
}
