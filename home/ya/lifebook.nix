{ ... }:

{
  imports = [
    ../../modules/home-manager/core
    ../../modules/home-manager/dev
    ../../modules/home-manager/gaming
    ../../modules/home-manager/desktop
  ];

  home.username = "ya";
  home.homeDirectory = "/home/ya";
}
