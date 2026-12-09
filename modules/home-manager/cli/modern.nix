{ pkgs, ... }:

{
  home.packages = [
    pkgs.bottom
    pkgs.bat
    pkgs.ripgrep
    pkgs.dust
    pkgs.fastfetch
    pkgs.fd
    pkgs.ueberzugpp
    pkgs.aider-chat
  ];

  programs = {

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    zellij.enable = true;

    pay-respects = {
      enable = true;
      enableFishIntegration = true;
    };

    eza = {
      enable = true;
      enableFishIntegration = true;
      icons = "auto";
      extraOptions = [
        "--group-directories-first"
        "--header"
      ];
    };

    atuin = {
      enable = true;
      enableFishIntegration = true;
      flags = [ "--disable-up-arrow" ];
    };

    zoxide = {
      enable = true;
      enableFishIntegration = true;
    };

    tealdeer = {
      enable = true;
      settings.updates.auto_update = true;
    };

    yazi = {
      enable = true;
      enableFishIntegration = true;
      shellWrapperName = "y";
    };
  };

  home.file.".aider.conf.yml".text = ''
    # WindowsのTailscale IPとポート
    openai-api-base: http://100.90.73.123:11434/v1

    # ダミーの文字列
    openai-api-key: ollama

    # 使用するモデル
    model: openai/qwen2.5-coder:14b

    # エディタの表示設定
    stream: true
    dark-mode: true

    # 自動コミットを無効化
    auto-commits: false

    # ファイルの自動検知
    watch-files: true
  '';

  programs.fish.shellAbbrs = {
    cat = "bat -pp";
    cd = "z";
    grep = "rg";
    find = "fd";
    fetch = "fastfetch";
    zj = "zellij";
  };
}
