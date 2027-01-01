# this kernel driver will be upstreamed, remove flake input when deleting this too
# StarTech USB3HDCAP kernel module, until your kernel ships it (merged for 7.5).
# Needs three flake inputs, all with flake = false:
#   usb3hdcap  github:mlaux/usb3hdcap
#   mst3367-h  file+https://raw.githubusercontent.com/torvalds/linux/36a892d0dc65d9e8720dba821643dd267079a54e/include/media/i2c/mst3367.h
#   tw9900-h   file+https://raw.githubusercontent.com/torvalds/linux/36a892d0dc65d9e8720dba821643dd267079a54e/include/media/i2c/tw9900.h
{
  config,
  inputs,
  lib,
  ...
}:
let
  usb3hdcap = config.boot.kernelPackages.callPackage (
    {
      stdenv,
      kernel,
      kernelModuleMakeFlags,
    }:
    stdenv.mkDerivation {
      pname = "usb3hdcap";
      version = "${inputs.usb3hdcap.shortRev}-${kernel.modDirVersion}";
      src = inputs.usb3hdcap;

      nativeBuildInputs = kernel.moduleBuildDependencies;
      makeFlags = kernelModuleMakeFlags;

      # The Makefile looks in include/, but the pinned repo has no headers there.
      # Take the two it needs from the mainline merge.
      preBuild = ''
        mkdir -p include/media/i2c
        cp ${inputs.mst3367-h} include/media/i2c/mst3367.h
        cp ${inputs.tw9900-h} include/media/i2c/tw9900.h
      '';

      # Call kbuild directly so this doesn't rely on the repo's make targets.
      buildPhase = ''
        runHook preBuild
        make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build \
          M="$PWD" $makeFlags modules
        runHook postBuild
      '';
      installPhase = ''
        runHook preInstall
        make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build \
          M="$PWD" $makeFlags INSTALL_MOD_PATH="$out" modules_install
        runHook postInstall
      '';

      meta.license = lib.licenses.gpl2Only;
    }
  ) { };
in
{
  # still remember to remove to debloat
  boot.extraModulePackages = lib.optional (lib.versionOlder config.boot.kernelPackages.kernel.version "7.5") usb3hdcap;
}
