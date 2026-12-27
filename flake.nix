{
    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

        home-manager.url = "github:nix-community/home-manager";
        home-manager.inputs.nixpkgs.follows = "nixpkgs";

        sops-nix.url = "github:Mic92/sops-nix";
        sops-nix.inputs.nixpkgs.follows = "nixpkgs";

        luciole.url = "github:noctalia-dev/luciole/cachix";

        niri-git = {
            url = "github:niri-wm/niri";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        aurora.url = "github:aurora-silicon/nixos-aurora";
    };

    outputs = inputs @ {
        nixpkgs,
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
                    ./modules/obsidian-wiki
                ];
            };
            # Main Laptop
            botzRus2 = nixpkgs.lib.nixosSystem {
                system = "aarch64-linux";
                specialArgs = {inherit inputs;};
                modules = [
                    ./hosts/botzRus2
                    ./modules/home
                    ./modules/dev.nix
                    ./modules/desktop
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
