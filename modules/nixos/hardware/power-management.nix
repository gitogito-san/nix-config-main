# modules/nixos/hardware/power-management.nix
{ pkgs, ... }:

{
  # TLP と競合する電源サービスを無効化
  systemd.services.NetworkManager-wait-online.enable = false;
  services.power-profiles-daemon.enable = false;
  services.auto-cpufreq.enable = false;

  # TLP 省電力設定（使い勝手と省電力のバランス重視）
  services.tlp = {
    enable = true;
    settings = {
      # CPU (amd_pstate=active 用)
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_AC = "balance_performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 1; # 徹底的にバッテリーを伸ばしたい場合は 0

      PLATFORM_PROFILE_ON_AC = "performance";
      PLATFORM_PROFILE_ON_BAT = "low-power";

      # PCIe / デバイス省電力 (Wi-Fi 02:00.0 は安定性のため除外)
      PCIE_ASPM_ON_AC = "default";
      PCIE_ASPM_ON_BAT = "powersave";
      RUNTIME_PM_ON_AC = "on";
      RUNTIME_PM_ON_BAT = "auto";
      RUNTIME_PM_DENYLIST = "02:00.0";
      USB_AUTOSUSPEND = 1;

      # Wi-Fi 安定性優先 + 画面パネルの省電力 (ABM)
      WIFI_PWR_ON_AC = "off";
      WIFI_PWR_ON_BAT = "off";
      AMDGPU_ABM_LEVEL_ON_AC = 0;
      AMDGPU_ABM_LEVEL_ON_BAT = 1;

      # バッテリー時の音量操作によるフリーズ・音切れを防止
      SOUND_POWER_SAVE_ON_AC = 0;
      SOUND_POWER_SAVE_ON_BAT = 0;

      # バッテリー劣化防止
      START_CHARGE_THRESH_BAT0 = 75;
      STOP_CHARGE_THRESH_BAT0 = 80;
    };
  };

  boot.kernelParams = [
    "amd_pstate=active"
    "nmi_watchdog=0"
    "button.lid_init_state=open" # パターンA: 富士通機の蓋状態バグ対策
  ];

  boot.extraModprobeConfig = ''
    options rtw89_pci disable_aspm_l1=y disable_aspm_l1ss=y
  '';

  boot.initrd.kernelModules = [ "amdgpu" ];

  security.pam.services.hyprlock = { };

  # 蓋と電源ボタンの挙動
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "lock";
    HandleLidSwitchDocked = "ignore";
    HandlePowerKey = "ignore";
  };

  # カバンの中での勝手なスリープ解除を防止
  systemd.services.disable-usb-wakeup = {
    description = "Disable unwanted ACPI wakeup triggers";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "disable-wakeup" ''
        for dev in XHC0 XHC1 XHC2 GPP2; do
          if grep -q "^$dev.*\*enabled" /proc/acpi/wakeup; then
            echo "$dev" > /proc/acpi/wakeup
          fi
        done
      '';
    };
  };

  powerManagement.enable = true;
}
