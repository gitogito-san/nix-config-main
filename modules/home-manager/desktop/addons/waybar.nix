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
          "wireplumber"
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
        "wireplumber" = {
          format = "{icon} {volume}%";
          format-muted = "󰝟 Muted";
          on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          on-click-right = "${pkgs.pavucontrol}/bin/pavucontrol";
          format-icons = [
            ""
            ""
            ""
          ];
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
          on-click = "${pkgs.wlogout}/bin/wlogout";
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
      #wireplumber,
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
      #wireplumber.muted {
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
# { pkgs, lib, ... }:

# let
#   font = "Hack Nerd Font";
# in
# {
#   programs.waybar = {
#     enable = true;
#     systemd = {
#       enable = true;
#       targets = [ "hyprland-session.target" ];
#     };
#     settings = [
#       {
#         name = "topbar";
#         layer = "top";
#         position = "top";
#         height = 22;
#         spacing = 10;

#         modules-left = [
#           "hyprland/workspaces"
#         ];
#         modules-center = [ "clock" ];
#         modules-right = [
#           "wireplumber"
#           "backlight"
#           "group/hardware"
#           "battery"
#           "custom/notification"
#           "idle_inhibitor"
#           "tray"
#         ];

#         "hyprland/workspaces" = {
#           format = "{name}";
#           on-click = "activate";
#         };

#         "clock" = {
#           format = "{:%H:%M   %Y-%m-%d}";
#           tooltip-format = "<big>{:%Y %B}</big>\n<tt><small>{calendar}</small></tt>";
#         };

#         "wireplumber" = {
#           format = "{volume}% {icon}";
#           format-muted = "󰝟";
#           on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
#           on-click-right = "${pkgs.pavucontrol}/bin/pavucontrol";
#           format-icons = [
#             ""
#             ""
#             ""
#           ];
#         };

#         "backlight" = {
#           device = "amdgpu_bl1";
#           format = "{percent}% {icon}";
#           interval = 1;
#           states = {
#             "high" = 100;
#           };
#           format-icons = [
#             ""
#             ""
#             ""
#             ""
#             ""
#             ""
#             ""
#             ""
#             ""
#           ];
#           scroll-step = 1.0;
#           min-length = 6;
#         };

#         "group/hardware" = {
#           orientation = "horizontal";

#           modules = [
#             "cpu"
#             "memory"
#             "temperature"
#             "disk"
#           ];

#           drawer = {
#             transition-duration = 500;
#             children-class = "hw-child";
#             transition-left-to-right = false;
#           };
#         };

#         "cpu" = {
#           format = "CPU {usage}% ";
#           interval = 2;
#         };

#         "temperature" = {
#           interval = 5;
#           critical-threshold = 80;
#           format = "{temperatureC}°C {icon}";
#           format-icons = [
#             ""
#             ""
#             ""
#           ];
#         };

#         "memory" = {
#           format = "Mem {}% ";
#           interval = 5;
#         };

#         "disk" = {
#           interval = 3600;
#           format = "Disk {percentage_used}% ";
#           path = "/";
#         };

#         "battery" = {
#           interval = 60;
#           states = {
#             warning = 30;
#             critical = 15;
#           };
#           format = "{capacity}% {icon}";
#           format-charging = "{capacity}% 󰚦";
#           format-plugged = "{capacity}% 󰚥";
#           format-icons = [
#             ""
#             ""
#             ""
#             ""
#             ""
#           ];
#         };

#         "custom/notification" = {
#           tooltip = false;
#           format = "{icon}";
#           format-icons = {
#             notification = "<span foreground='#bf616a'><sup></sup></span>";
#             none = "";
#             dnd-notification = "<span foreground='#bf616a'><sup></sup></span>";
#             dnd-none = "";
#             inhibited-notification = "<span foreground='#bf616a'><sup></sup></span>";
#             inhibited-none = "";
#             dnd-inhibited-notification = "<span foreground='#bf616a'><sup></sup></span>";
#             dnd-inhibited-none = "";
#           };
#           return-type = "json";
#           exec-if = "which swaync-client";
#           exec = "swaync-client -swb";
#           on-click = "swaync-client -t -sw";
#           on-click-right = "swaync-client -d -sw";
#           escape = true;
#         };

#         "idle_inhibitor" = {
#           format = "{icon}";
#           format-icons = {
#             activated = "";
#             deactivated = "";
#           };
#           tooltip-format-activated = "スリープ防止: オン";
#           tooltip-format-deactivated = "スリープ防止: オフ";
#         };

#         "tray" = {
#           spacing = 10;
#         };
#       }

#       {
#         name = "bottombar";
#         layer = "top";
#         position = "bottom";
#         height = 20;
#         spacing = 14;

#         modules-left = [ "mpris" ];
#         modules-center = [ "hyprland/window" ];
#         modules-right = [
#           "network"
#           "custom/power"
#         ];

#         "mpris" = {
#           format = "{player_icon} {dynamic}";
#           format-paused = "{status_icon} <i>{dynamic}</i>";
#           player-icons = {
#             default = "";
#             spotify = "";
#             firefox = "";
#           };
#           status-icons = {
#             paused = "";
#           };
#           max-length = 40;
#         };

#         "hyprland/window" = {
#           max-length = 50;
#         };

#         "network" = {
#           interval = 2;
#           format-wifi = "<span color='#7dcfff'>↓{bandwidthDownBytes}</span> <span color='#bb9af7'>↑{bandwidthUpBytes}</span> {essid} ";
#           format-ethernet = "<span color='#7dcfff'>↓{bandwidthDownBytes}</span> <span color='#bb9af7'>↑{bandwidthUpBytes}</span> {ipaddr} ";
#           format-disconnected = "⚠ Disconnected";
#           tooltip-format = "{ifname} via {gwaddr}";
#           on-click-right = "${pkgs.networkmanagerapplet}/bin/nm-connection-editor";
#           min-length = 30;
#           justify = "center";
#         };

#         "custom/power" = {
#           format = "";
#           tooltip = false;
#           on-click = "${pkgs.wlogout}/bin/wlogout";
#         };
#       }
#     ];

#     style = ''
#        * {
#          border: none;
#          border-radius: 0;
#          font-family: "${font}";
#          min-height: 0;
#        }

#        window#waybar {
#          opacity: 0.95;
#        }
#        window#waybar.bottombar {
#          opacity: 0.90;
#        }

#        #clock,
#        #battery,
#        #tray,
#        #mpris,
#        #network,
#        #language,
#        #window,
#        #wireplumber,
#        #backlight {
#          padding: 0 6px;
#          margin: 0 2px;
#        }

#        #clock {
#          font-weight: bold;
#        }

#        #battery.charging, #battery.plugged, #mpris {
#          color: #9ece6a;
#        }

#        #battery.critical:not(.charging) {
#          animation-name: blink;
#          animation-duration: 0.5s;
#          animation-iteration-count: infinite;
#          animation-direction: alternate;
#        }

#        #workspaces {
#          margin: 0 5px;
#        }
#        #workspaces button {
#          padding: 0 4px;
#          transition: all 0.2s ease-in-out;
#        }

#       #hardware {
#          margin: 0 4px;
#        }
#        #cpu {
#          background-color: #4c566a;
#          color: #88c0d0;
#          padding: 0 8px;
#          border-radius: 4px;
#          margin: 0;
#        }
#        #memory, #disk, #temperature {
#          background-color: #3b4252;
#          padding: 0 8px;
#          margin: 0 1px;
#        }
#        #memory { color: #bb9af7; }
#        #disk { color: #e0af68; }
#        #temperature { color: #81a1c1; }

#        #hardware.hovered #cpu, #hardware.show #cpu {
#          border-top-right-radius: 0;
#          border-bottom-right-radius: 0;
#        }

#        #custom-notification {
#          font-family: "Hack Nerd Font";
#          font-size: 18px;
#          padding: 0 4px;
#          margin-left: 6px;
#          margin-right: 4px;
#        }

#        #custom-power {
#          margin-right: 12px;
#          padding: 0 6px;
#        }

#        @keyframes blink {
#          to { color: #ffffff; }
#        }
#     '';
#   };
#   systemd.user.services.waybar.Service = {
#     Restart = lib.mkForce "always";
#     RestartSec = lib.mkForce 1;
#   };

#   services.playerctld.enable = true;
#   home.packages = [
#     pkgs.playerctl
#   ];
# }
