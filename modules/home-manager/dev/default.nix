{ pkgs, ... }:

{
  imports = [
    ./helix-lsp.nix
  ];

  home.packages = [
    pkgs.gcc
    pkgs.cargo
    pkgs.yt-dlp
    pkgs.ffmpeg
  ];
}
