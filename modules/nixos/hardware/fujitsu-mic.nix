{ config, pkgs, ... }:
let
  kernel = config.boot.kernelPackages.kernel;

  acp6xMachPatched = pkgs.stdenv.mkDerivation {
    pname = "snd-soc-acp6x-mach-fujitsu";
    version = kernel.version;

    src = kernel.src;
    nativeBuildInputs = kernel.moduleBuildDependencies;

    unpackPhase = ''
      if [ -d "$src" ]; then
        cp -r "$src/sound/soc/amd/yc" ./yc
      else
        tar -xf "$src" --wildcards '*/sound/soc/amd/yc/*'
        mv linux-*/sound/soc/amd/yc ./yc
      fi
      cd yc
    '';

    patchPhase = ''
      substituteInPlace acp6x-mach.c \
        --replace-fail \
          'static const struct dmi_system_id yc_acp_quirk_table[] = {' \
          'static const struct dmi_system_id yc_acp_quirk_table[] = {
      	{
      		.driver_data = &acp6x_card,
      		.matches = {
      			DMI_MATCH(DMI_SYS_VENDOR, "FUJITSU CLIENT COMPUTING LIMITED"),
      			DMI_MATCH(DMI_BOARD_NAME, "FJNBB82"),
      		}
      	},'

      cat > Makefile <<'EOF'
      obj-m += snd-soc-acp6x-mach.o
      snd-soc-acp6x-mach-objs := acp6x-mach.o
      EOF
    '';

    buildPhase = ''
      make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build \
        M=$PWD \
        modules
    '';

    installPhase = ''
      make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build \
        M=$PWD \
        INSTALL_MOD_PATH=$out \
        INSTALL_MOD_DIR=updates \
        modules_install
    '';
  };
in
{
  boot.extraModulePackages = [ acp6xMachPatched ];
}
