{ pkgs, ... }:
{
  virtualisation.libvirtd = {
    enable = true;
    onBoot = "ignore"; # don't bring the VM back on its own
    onShutdown = "shutdown"; # ACPI shutdown instead of saving RAM to disk
    qemu = {
      package = pkgs.qemu_kvm; # host arch only
      swtpm.enable = true; # emulated TPM
      vhostUserPackages = [ pkgs.virtiofsd ]; # host <-> guest shared folder
    };
  };

  virtualisation.spiceUSBRedirection.enable = true;

  networking.firewall.interfaces.virbr0 = {
    allowedUDPPorts = [
      53
      67
    ];
    allowedTCPPorts = [
      53
      1935 # rtmp, maybe colocate somewhere else
    ];
  };

  programs.dconf.enable = true; # for virt-manager settings from home-manager
  users.users.zach.extraGroups = [ "libvirtd" ];
}
