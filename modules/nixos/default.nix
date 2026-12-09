# modules/nixos/default.nix
{ ... }:

{
  imports = [
    ./core
    ./desktop
    ./server
  ];
}
