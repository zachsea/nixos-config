{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pixie-sddm = {
      url = "github:xCaptaiN09/pixie-sddm";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak = {
      url = "github:gmodena/nix-flatpak";
    };
    lazyvim = {
      url = "github:pfassina/lazyvim-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-std = {
      url = "github:chessai/nix-std";
    };
    wayimg = {
      url = "github:zachsea/wayimg";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    usb3hdcap = {
      url = "github:mlaux/usb3hdcap";
      flake = false;
    };
    mst3367-h = {
      url = "file+https://raw.githubusercontent.com/torvalds/linux/36a892d0dc65d9e8720dba821643dd267079a54e/include/media/i2c/mst3367.h";
      flake = false;
    };
    tw9900-h = {
      url = "file+https://raw.githubusercontent.com/torvalds/linux/36a892d0dc65d9e8720dba821643dd267079a54e/include/media/i2c/tw9900.h";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      disko,
      home-manager,
      pixie-sddm,
      nix-flatpak,
      lazyvim,
      sops-nix,
      stylix,
      nix-std,
      wayimg,
      ...
    }@inputs:
    let
      stateVersion = "26.05"; # do NOT change after install
      std = nix-std.lib;
    in
    {
      nixosConfigurations.fumo = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs stateVersion std; };
        modules = [
          disko.nixosModules.disko
          home-manager.nixosModules.home-manager
          {
            home-manager.extraSpecialArgs = {
              inherit inputs stateVersion std;
            };
          }
          sops-nix.nixosModules.sops
          stylix.nixosModules.stylix
          ./hosts/fumo
        ];
      };
    };
}
