# modules/nixos/desktop/lighting.nix
{ pkgs, ... }:

{
  # KVM / QEMU / virt-manager (Windows VM 用)
  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      swtpm.enable = true; # Windows 11 等でも使えるよう TPM 有効化
    };
  };

  programs.virt-manager.enable = true;

  # DoctorMX 箱を VM へワンクリックで渡すための USB パススルー
  virtualisation.spiceUSBRedirection.enable = true;

  # ya ユーザーが仮想マシンを操作できるようにする
  users.users.ya.extraGroups = [
    "libvirtd"
    "kvm"
  ];

  # QLC+ Web UI (9999) と Art-Net (6454) を許可
  networking.firewall = {
    allowedTCPPorts = [ 9999 ];
    allowedUDPPorts = [ 6454 ];
  };
}
