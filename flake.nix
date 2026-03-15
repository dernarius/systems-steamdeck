{
  description = "Steam Deck NixOS Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    
    jovian.url = "github:Jovian-Experiments/Jovian-NixOS";
    
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, jovian, disko, ... }: {
    
    nixosConfigurations.steamdeck = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        jovian.nixosModules.default
        disko.nixosModules.disko
        ./configuration.nix
        ./disk-config.nix
      ];
    };

    nixosConfigurations.iso = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        jovian.nixosModules.default
        disko.nixosModules.disko
        ({ modulesPath, ... }: {
          imports = [ "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix" ];
        })
        {
          environment.etc."disk-config.nix".source = ./disk-config.nix;

          environment.systemPackages = [ 
            self.nixosConfigurations.steamdeck.config.system.build.toplevel
            disko.packages.x86_64-linux.disko
          ];

          environment.interactiveShellInit = ''
            install-offline() {
              echo "1. DESTROYING, Formatting, and Mounting Disks..."
              
              sudo ${disko.packages.x86_64-linux.disko}/bin/disko --mode destroy,format,mount /etc/disk-config.nix
              
              echo "2. Installing System from ISO store..."
              
              # We interpolate the path to the system directly here
              sudo nixos-install --system ${self.nixosConfigurations.steamdeck.config.system.build.toplevel} --root /mnt --no-root-passwd
              
              echo "3. Done! Unmounting..."
              sudo umount -R /mnt
              echo "You can now type 'reboot' to start your Steam Deck."
            }
          '';
          
          services.getty.autologinUser = "nixos";
        }
      ];
    };

    packages.x86_64-linux.iso = self.nixosConfigurations.iso.config.system.build.isoImage;
  };
}
