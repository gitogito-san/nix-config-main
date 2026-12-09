{ pkgs, ... }:

{
  # Image viewer (imv)
  home.packages = [ pkgs.imv ];
  xdg.configFile."imv/config".text = ''
    [options]
    background = 1e1e2e
    overlay = true
    upscaling = next-neighbor
  '';

  # Video player (mpv)
  programs.mpv = {
    enable = true;
    config = {
      profile = "gpu-hq";
      vo = "gpu";
      hwdec = "auto-safe";

      osc = "no";
      border = "no";
      keep-open = "yes";

      screenshot-format = "png";
      screenshot-template = "%F-%P-shot";
      screenshot-directory = "~/Pictures/Screenshots";
    };
    scripts = [ pkgs.mpvScripts.mpris ];
  };

  # PDF viewer (zathura)
  programs.zathura = {
    enable = true;
    options = {
      selection-clipboard = "clipboard";
      recolor = true;
      recolor-keephue = true;
    };
  };
}
