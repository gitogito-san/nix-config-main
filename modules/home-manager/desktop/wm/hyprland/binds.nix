{ pkgs, ... }:

let
  terminal = "${pkgs.foot}/bin/footclient";
  menu = "${pkgs.fuzzel}/bin/fuzzel";
  fileManager = "${pkgs.thunar}/bin/thunar";
  lock = "${pkgs.hyprlock}/bin/hyprlock";

  grim = "${pkgs.grim}/bin/grim";
  slurp = "${pkgs.slurp}/bin/slurp";
  satty = "${pkgs.satty}/bin/satty";
  wlCopy = "${pkgs.wl-clipboard}/bin/wl-copy";
  cliphist = "${pkgs.cliphist}/bin/cliphist";
  zenity = "${pkgs.zenity}/bin/zenity";
  wpctl = "${pkgs.wireplumber}/bin/wpctl";
  brightnessctl = "${pkgs.brightnessctl}/bin/brightnessctl";
  playerctl = "${pkgs.playerctl}/bin/playerctl";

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
in
{
  wayland.windowManager.hyprland.extraLuaFiles.binds = {
    autoLoad = true;
    content = ''
      local mainMod = "SUPER"
      local terminal = "${terminal}"
      local menu = "${menu} --hide-before-typing --lines 3 --width 40"

      -- Brightness
      hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("${brightnessctl} set 5%+"))
      hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("${brightnessctl} set 5%-"))

      -- Core Apps & Actions
      hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
      hl.bind(mainMod .. " + SHIFT + Return", hl.dsp.exec_cmd("toggle-term"))
      hl.bind(mainMod .. " + Q", hl.dsp.window.close())
      hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("${fileManager}"))
      hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
      hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("web-search"))
      hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("power-menu"))
      hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("${lock}"))
      hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("${cliphist} list | ${menu} -d -w 80% | ${cliphist} decode | ${wlCopy}"))
      hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exit())
      hl.bind(mainMod .. " + SHIFT + P", function()
        hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
      end)
      hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("${pkgs.equibop}/bin/equibop"))
      hl.bind(mainMod .. " + ALT + Print", hl.dsp.exec_cmd("record-screen"))

      -- Focus
      hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
      hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
      hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
      hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

      -- Move Window
      hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left" }))
      hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
      hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up" }))
      hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down" }))

      -- Workspaces (1-10)
      for i = 1, 10 do
        local key = tostring(i % 10)
        local ws = tostring(i)
        hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = ws }))
        hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = ws }))
      end

      -- Screenshot & OCR
      -- Print: 範囲選択して Satty で編集/保存/コピー
      -- SHIFT + Print: 全画面を Satty で開く
      -- SUPER + Print: 範囲選択して即クリップボードへコピー
      -- SUPER + SHIFT + Print: 選択範囲を OCR & 日本語翻訳
      hl.bind("Print", hl.dsp.exec_cmd([[${grim} -g "$(${slurp})" - | ${satty} --filename -]]))
      hl.bind("SHIFT + Print", hl.dsp.exec_cmd("${grim} - | ${satty} --filename -"))
      hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd([[${grim} -g "$(${slurp})" - | ${wlCopy}]]))
      hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd("${ocrCopyTranslate}"))

      -- Window State
      hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
      hl.bind(mainMod .. " + space", hl.dsp.window.float({ action = "toggle" }))

      -- Resize
      hl.bind(mainMod .. " + CTRL + left", hl.dsp.window.resize({ x = -40, y = 0, relative = true }))
      hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.resize({ x = 40, y = 0, relative = true }))
      hl.bind(mainMod .. " + CTRL + up", hl.dsp.window.resize({ x = 0, y = -40, relative = true }))
      hl.bind(mainMod .. " + CTRL + down", hl.dsp.window.resize({ x = 0, y = 40, relative = true }))

      -- Power Button
      hl.bind("XF86PowerOff", hl.dsp.exec_cmd("power-menu"))

      -- Repeating (binde)
      hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true })
      hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeating = true })

      -- Locked (bindl)
      hl.bind("XF86AudioMute", hl.dsp.exec_cmd("${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
      hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
      hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("${playerctl} play-pause"), { locked = true })
      hl.bind("XF86AudioStop", hl.dsp.exec_cmd("${playerctl} stop"), { locked = true })
      hl.bind("XF86AudioNext", hl.dsp.exec_cmd("${playerctl} next"), { locked = true })
      hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("${playerctl} previous"), { locked = true })

      -- Mouse (bindm)
      hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
      hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
    '';
  };
}
