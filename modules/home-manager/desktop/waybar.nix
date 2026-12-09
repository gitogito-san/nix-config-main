{ pkgs, lib, ... }:

let
  font = "Hack Nerd Font";
in
{
  programs.waybar = {
    enable = true;
    systemd = {
      enable = true;
      targets = [ "hyprland-session.target" ];
    };

    settings = [
      {
        name = "topbar";
        layer = "top";
        position = "top";
        height = 28;
        spacing = 6;
        margin-top = 6;
        margin-left = 10;
        margin-right = 10;

        modules-left = [
          "hyprland/workspaces"
        ];
        modules-center = [
          "clock"
        ];
        modules-right = [
          "idle_inhibitor"
          "pulseaudio"
          "backlight"
          "battery"
          "custom/notification"
          "tray"
          "custom/power"
        ];

        # --- ワークスペース ---
        "hyprland/workspaces" = {
          format = "{name}";
          on-click = "activate";
          all-outputs = true;
          sort-by-number = true;
        };

        # --- 時計 & カレンダー ---
        "clock" = {
          format = "{:%H:%M   %Y-%m-%d}";
          tooltip-format = "<tt><small>{calendar}</small></tt>";
          calendar = {
            mode = "year";
            mode-mon-col = 3;
            weeks-pos = "right";
            on-scroll = 1;
            format = {
              months = "<span color='#ffead3'><b>{}</b></span>";
              days = "<span color='#ecc6d9'><b>{}</b></span>";
              weeks = "<span color='#99ffdd'><b>W{}</b></span>";
              weekdays = "<span color='#ffcc66'><b>{}</b></span>";
              today = "<span color='#ff6699'><b><u>{}</u></b></span>";
            };
          };
        };

        # --- 音量（講義中の爆音防止） ---
        "pulseaudio" = {
          format = "{icon} {volume}%";
          format-muted = "󰝟 Muted";
          on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          on-click-right = "${pkgs.pavucontrol}/bin/pavucontrol";
          scroll-step = 5;
          format-icons = {
            default = [
              ""
              ""
              ""
            ];
          };
        };

        # --- 画面輝度（省電力の要：intervalを消してイベント駆動化） ---
        "backlight" = {
          device = "amdgpu_bl1";
          format = "{icon} {percent}%";
          format-icons = [
            ""
            ""
            ""
            ""
            ""
            ""
            ""
            ""
            ""
          ];
          scroll-step = 2.0;
        };

        # --- バッテリー（残り時間表示を追加） ---
        "battery" = {
          interval = 60;
          states = {
            warning = 25;
            critical = 10;
          };
          format = "{icon} {capacity}%";
          format-charging = "󰚦 {capacity}% ({time})";
          format-plugged = "󰚥 {capacity}%";
          format-time = "{H}h {M}m";
          tooltip-format = "{timeTo} ({power}W)";
          format-icons = [
            ""
            ""
            ""
            ""
            ""
          ];
        };

        # --- スリープ防止（課題・発表用） ---
        "idle_inhibitor" = {
          format = "{icon}";
          format-icons = {
            activated = "";
            deactivated = "";
          };
          tooltip-format-activated = "スリープ防止: オン";
          tooltip-format-deactivated = "スリープ防止: オフ";
        };

        # --- SwayNC 通知 ---
        "custom/notification" = {
          tooltip = false;
          format = "{icon}";
          format-icons = {
            notification = "<span foreground='#f38ba8'><sup></sup></span>";
            none = "";
            dnd-notification = "<span foreground='#f38ba8'><sup></sup></span>";
            dnd-none = "";
          };
          return-type = "json";
          exec-if = "which swaync-client";
          exec = "swaync-client -swb";
          on-click = "swaync-client -t -sw";
          on-click-right = "swaync-client -d -sw";
          escape = true;
        };

        "tray" = {
          spacing = 8;
        };

        "custom/power" = {
          format = "";
          tooltip = false;
          on-click = "power-menu";
        };
      }
    ];

    # --- CSS: Stylixの変数を活かしたカプセル（ピル）型デザイン ---
    style = ''
      * {
        border: none;
        border-radius: 0;
        font-family: "${font}";
        font-size: 13px;
        min-height: 0;
      }

      /* バー自体は透明にして浮かせる（アイランド化） */
      window#waybar {
        background: transparent;
      }

      /* ワークスペースのカプセル */
      #workspaces {
        background-color: @base01;
        padding: 2px 4px;
        border-radius: 14px;
        margin: 0;
      }

      #workspaces button {
        padding: 0 8px;
        color: @base04;
        border-radius: 10px;
        transition: all 0.2s ease-in-out;
      }

      #workspaces button.active {
        color: @base00;
        background-color: @base0D; /* アクセントカラー */
        font-weight: bold;
      }

      #workspaces button.urgent {
        background-color: @base08;
        color: @base00;
      }

      /* 中央の時計カプセル */
      #clock {
        background-color: @base01;
        color: @base05;
        padding: 2px 14px;
        border-radius: 14px;
        font-weight: bold;
      }

      /* 右側の各モジュール（それぞれ小さなピルにする） */
      #idle_inhibitor,
      #pulseaudio,
      #backlight,
      #battery,
      #custom-notification,
      #tray,
      #custom-power {
        background-color: @base01;
        color: @base05;
        padding: 2px 10px;
        border-radius: 14px;
        margin: 0;
      }

      /* ミュート時の警告感 */
      #pulseaudio.muted {
        color: @base08;
      }

      /* バッテリー警告 */
      #battery.warning:not(.charging) {
        color: @base0A;
      }

      #battery.critical:not(.charging) {
        background-color: @base08;
        color: @base00;
      }

      #battery.charging, #battery.plugged {
        color: @base0B;
      }

      #custom-power {
        padding: 2px 10px;
        color: @base08;
      }
    '';
  };

  systemd.user.services.waybar.Service = {
    Restart = lib.mkForce "always";
    RestartSec = lib.mkForce 1;
  };
}
