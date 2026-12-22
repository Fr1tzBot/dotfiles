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

        niri-git = {
            url = "github:niri-wm/niri";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        # Touch ID userspace and the kernel's patched bindgen for modules/mesa. Not followed: its packages are
        # built from its own nixpkgs and apple-silicon pins, as Aurora tests them.
        nixos-aurora.url = "github:aurora-silicon/nixos-aurora";

        # Kernel and m1n1 sources for modules/mesa, pinned by commit so `nix flake update` never moves them. Bump by
        # editing the commit, then `nix flake lock`, rebuild and check Touch ID.
        linux-aurora = {
            url = "git+https://github.com/omacom/linux-aurora?rev=ce3c5d3c95d223830edc7f722cccc726ec0f20d9&shallow=1"; # integration/aurora-7.3, 2026-11-20
            flake = false;
        };
        m1n1-aurora = {
            url = "github:omacom/m1n1/ba130ffbeeadaa35215ed88b07ebcee3199d0be7"; # integration/aurora, 2026-11-10
            flake = false;
        };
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
            # Main Server
            rex = nixpkgs.lib.nixosSystem {
                system = "x86_64-linux";
                specialArgs = {inherit inputs;};
                modules = [
                    ./hosts/rex
                    ./modules/base
                    ./modules/home
                    ./modules/dev.nix
                ];
            };
        };
    };
}
