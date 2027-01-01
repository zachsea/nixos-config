{
  pkgs,
  inputs,
  stateVersion,
  ...
}:
let
  host = {
    monitors = {
      primary = "DP-3";
      secondary = "DP-2";
    };
  };
in
{
  imports = [
    ./hardware-configuration.nix
    ./disko-config.nix
    ./mounts.nix
    ./overlays.nix
    ../../modules/nixos/boot.nix
    ../../modules/nixos/nvidia.nix
    ../../modules/nixos/networking.nix
    ../../modules/nixos/users.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/audio.nix
    ../../modules/nixos/nix-settings.nix
    ../../modules/nixos/rgb.nix
    ../../modules/nixos/cachix.nix
    ../../modules/nixos/sops.nix
    ../../modules/nixos/steam.nix
    ../../modules/nixos/tablet.nix
    ../../modules/nixos/wine.nix
    ../../modules/nixos/bluetooth.nix
    ../../modules/nixos/razer.nix
    ../../modules/nixos/smartctl.nix
    ../../modules/nixos/usb.nix
    ../../modules/nixos/fonts.nix
    ../../modules/nixos/usb3hdcap.nix
    ../../modules/nixos/virtualisation.nix

    ../../cmake-lint-fix.nix
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelModules = [ "kvm-amd" ];

  networking.hostName = "fumo";
  time.timeZone = "America/Los_Angeles";

  services.flatpak.enable = true;

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {
      inherit (host) monitors;
      inherit stateVersion;
    };
    sharedModules = [
      inputs.nix-flatpak.homeManagerModules.nix-flatpak
      inputs.stylix.homeModules.stylix
    ];
    users.zach = import ../../home/zach;
  };

  system.stateVersion = stateVersion;
}
