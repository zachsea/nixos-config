{ config, pkgs, ... }:
let
  uri = "qemu:///system";
  virtioIso = "${config.xdg.dataHome}/win11/virtio-win.iso";

  win11-create = pkgs.writeShellApplication {
    name = "win11-create";
    runtimeInputs = [ pkgs.virt-manager ]; # provides virt-install
    text = ''
      iso=''${1:?usage: win11-create /path/to/win11-iot-ltsc.iso}
      share="$HOME/vm-share"
      mkdir -p "$share"

      virt-install \
        --connect ${uri} \
        --name win11 \
        --osinfo win11 \
        --memory 8192 \
        --vcpus 8,sockets=1,cores=4,threads=2 \
        --cpu host-passthrough \
        --boot uefi \
        --tpm model=tpm-crb,backend.type=emulator,backend.version=2.0 \
        --disk size=64,format=qcow2,bus=virtio,discard=unmap \
        --cdrom "$iso" \
        --disk path=${virtioIso},device=cdrom \
        --network network=default,model=virtio \
        --graphics spice \
        --video virtio \
        --memorybacking source.type=memfd,access.mode=shared \
        --filesystem source="$share",target.dir=share,driver.type=virtiofs
    '';
  };

  win11 = pkgs.writeShellApplication {
    name = "win11";
    runtimeInputs = [
      pkgs.libvirt
      pkgs.virt-viewer
    ];
    text = ''
      if [ "$(virsh -c ${uri} domstate win11)" != running ]; then
        virsh -c ${uri} start win11
      fi
      exec virt-viewer -c ${uri} --wait win11
    '';
  };
in
{
  home.packages = [
    pkgs.virt-manager
    pkgs.virt-viewer
    win11-create
    win11
  ];

  xdg.dataFile."win11/virtio-win.iso".source = pkgs.virtio-win.src;

  home.sessionVariables.LIBVIRT_DEFAULT_URI = uri;

  dconf.settings."org/virt-manager/virt-manager/connections" = {
    autoconnect = [ uri ];
    uris = [ uri ];
  };

  xdg.desktopEntries.win11 = {
    name = "Windows 11 VM";
    exec = "${win11}/bin/win11";
    icon = "computer";
    categories = [ "System" ];
  };
}
