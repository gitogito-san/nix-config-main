{
  programs.satty = {
    enable = true;
    settings = {
      general = {
        initial-tool = "arrow";
        copy-command = "wl-copy";
        output-filename = "~/Pictures/Screenshots/screenshot-%Y-%m-%d_%H:%M:%S.png";
        early-exit = [ "all" ];
      };
    };
  };
}
