{ ... }:

{
  imports = [
    ./cli.nix
    ./fish.nix
    ./git.nix
    ./helix.nix
    ./ssh.nix
    ./starship.nix
  ];

  programs.home-manager.enable = true;
  home.stateVersion = "25.11";
}
