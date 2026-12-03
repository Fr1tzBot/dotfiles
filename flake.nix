{
    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

        apple-silicon.url = "github:nix-community/nixos-apple-silicon";

        home-manager.url = "github:nix-community/home-manager";
        home-manager.inputs.nixpkgs.follows = "nixpkgs";

        nixpkgs-asahi.follows = "apple-silicon/nixpkgs";

        sops-nix.url = "github:Mic92/sops-nix";
        sops-nix.inputs.nixpkgs.follows = "nixpkgs";

        luciole.url = "github:noctalia-dev/luciole/cachix";

        # Touch ID userspace and the kernel's patched bindgen for modules/mesa. Not followed: its packages are
        # built from its own nixpkgs and apple-silicon pins, as Aurora tests them.
        nixos-aurora.url = "github:aurora-silicon/nixos-aurora";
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
                    ./modules/home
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
                    ./modules/home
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
                    ./modules/home
                    ./modules/dev.nix
                    ./modules/base
                ];
            };
            # Remote build LXC
            jesse = nixpkgs.lib.nixosSystem {
                system = "x86_64-linux";
                specialArgs = {inherit inputs;};
                modules = [
                    ./hosts/jesse
                    ./modules/base
                    ./modules/home
                ];
            };
            # Cloud Replacement LXC
            kickback = nixpkgs.lib.nixosSystem {
                system = "x86_64-linux";
                specialArgs = {inherit inputs;};
                modules = [
                    ./hosts/kickback
                    ./modules/base
                    ./modules/home
                ];
            };
        };
    };
}
