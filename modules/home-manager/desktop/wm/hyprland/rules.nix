{ ... }:

{
  wayland.windowManager.hyprland.extraLuaFiles.rules = {
    autoLoad = true;
    content = ''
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

      hl.gesture({ fingers = 4, direction = "left", action = function() hl.dispatch(hl.dsp.window.move({ monitor = "left" })) end })
      hl.gesture({ fingers = 4, direction = "right", action = function() hl.dispatch(hl.dsp.window.move({ monitor = "right" })) end })
      hl.gesture({ fingers = 4, direction = "up", action = function() hl.dispatch(hl.dsp.window.move({ workspace = "special:magic", follow = false })) end })
      hl.gesture({ fingers = 4, direction = "down", action = function() hl.dispatch(hl.dsp.workspace.toggle_special("magic")) end })

      -- Per-device input (US Keyboards)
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

      -- Window rules: ユーティリティ & ダイアログは中央に float
      for _, cls in ipairs({
        "^(org.pulseaudio.pavucontrol)$",
        "^(xdg-desktop-portal-gtk)$",
        "^(.blueman-manager-wrapped)$",
        "^(nm-connection-editor)$",
        "^(nwg-displays)$",
        "^(zenity)$",
        "^(gcr-prompter)$",
        "^(org.gnome.seahorse.Application)$",
        "^(imv)$",
      }) do
        hl.window_rule({
          match = { class = cls },
          float = true,
          center = true,
        })
      end

      -- Thunar の進捗・リネームダイアログ
      hl.window_rule({
        match = { class = "^(thunar)$", title = "^(ファイル操作の進行状況|File Operation Progress|名前の変更|Rename.*)$" },
        float = true,
        center = true,
      })

      -- ファイル選択 / 保存ダイアログ
      hl.window_rule({
        match = { title = "^(Open File|Save As|Select File|ファイルを開く|名前を付けて保存|フォルダーの選択).*$" },
        float = true,
        center = true,
        size = "60% 70%",
      })

      -- Firefox のピクチャーインピクチャー (全ワークスペース追従)
      hl.window_rule({
        match = { class = "^(firefox)$", title = "^(Picture-in-Picture|ピクチャーインピクチャー)$" },
        float = true,
        pin = true,
      })

      -- Steam のサブウィンドウ
      hl.window_rule({
        match = { class = "^(steam)$", title = "^(Friends List|Steam Settings|フレンドリスト|設定)$" },
        float = true,
      })

      -- Scratchpad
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
    '';
  };
}
