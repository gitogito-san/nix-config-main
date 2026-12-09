{
  pkgs,
  lib,
  config,
  ...
}:
{
  home.packages = [
    pkgs.nwg-displays
    pkgs.wlr-randr
  ];

  home.activation = {
    createMonitorConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      for f in monitors.lua workspaces.lua; do
        if [ ! -f "${config.home.homeDirectory}/.config/hypr/$f" ]; then
          touch "${config.home.homeDirectory}/.config/hypr/$f"
        fi
      done
    '';
  };
}
