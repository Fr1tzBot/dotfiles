{
    inputs = {
        apple-silicon.url = "github:nix-community/nixos-apple-silicon";
        home-manager.url = "github:nix-community/home-manager";
        home-manager.inputs.nixpkgs.follows = "nixpkgs";
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
        nixpkgs-asahi.follows = "apple-silicon/nixpkgs";
        # Pinned for Obsidian: Electron 45.4.1 breaks it (#16)
        nixpkgs-electron-pin.url = "github:NixOS/nixpkgs/04906337b6d53e8bb0eaf0470ae9f070a4d4eb55";
    };

    outputs = inputs @ {
        nixpkgs,
        nixpkgs-asahi,
        apple-silicon,
        ...
    }: {
        nixosConfigurations = {
            # Desktop PC
            antilles = nixpkgs.lib.nixosSystem {
                system = "x86_64-linux";
                specialArgs = {inherit inputs;};
                modules = [
                    ./hosts/antilles
                    ./modules/base
                    ./modules/cli.nix
                    ./modules/home.nix
                    ./modules/dev.nix
                    ./modules/desktop
                ];
            };
            # Main Laptop
            botzRus2 = nixpkgs-asahi.lib.nixosSystem {
                system = "aarch64-linux";
                specialArgs = {inherit inputs;};
                modules = [
                    apple-silicon.nixosModules.default
                    ./hosts/botzRus2
                    ./modules/base
                    ./modules/cli.nix
                    ./modules/home.nix
                    ./modules/dev.nix
                    ./modules/desktop
                    ./modules/mesa
                ];
            };
            # Octoprint PC
            huyang = nixpkgs.lib.nixosSystem {
                system = "x86_64-linux";
                specialArgs = {inherit inputs;};
                modules = [
                    ./hosts/huyang
                    ./modules/base
                    ./modules/cli.nix
                    ./modules/home.nix
                    ./modules/dev.nix
                    ./modules/desktop
                ];
            };
            # Remote build LXC
            jesse = nixpkgs.lib.nixosSystem {
                system = "x86_64-linux";
                specialArgs = {inherit inputs;};
                modules = [
                    ./hosts/jesse
                    ./modules/base/locale.nix
                    ./modules/base/maintenance.nix
                    ./modules/base/network.nix
                    ./modules/base/nix.nix
                    ./modules/base/security.nix
                    ./modules/base/users.nix
                    ./modules/cli.nix
                    ./modules/home.nix
                ];
            };
            # Cloud Replacement LXC
            kickback = nixpkgs.lib.nixosSystem {
                system = "x86_64-linux";
                specialArgs = {inherit inputs;};
                modules = [
                    ./hosts/kickback
                    ./modules/base/locale.nix
                    ./modules/base/maintenance.nix
                    ./modules/base/network.nix
                    ./modules/base/nix.nix
                    ./modules/base/security.nix
                    ./modules/base/users.nix
                    ./modules/cli.nix
                    ./modules/home.nix
                ];
            };
        };
    };
}
