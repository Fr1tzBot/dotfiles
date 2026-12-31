{
    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

        home-manager.url = "github:nix-community/home-manager";
        home-manager.inputs.nixpkgs.follows = "nixpkgs";

        sops-nix.url = "github:Mic92/sops-nix";
        sops-nix.inputs.nixpkgs.follows = "nixpkgs";

        luciole.url = "github:noctalia-dev/luciole/cachix";

        aurora.url = "github:aurora-silicon/nixos-aurora/channel-testing";
    };

    outputs = inputs @ {nixpkgs, ...}: let
        inherit (nixpkgs) lib;

        # One entry per host; nixosConfigurations and the VM tests in checks are both built from it.
        hosts = {
            # Desktop PC
            antilles = {
                system = "x86_64-linux";
                modules = [
                    ./hosts/antilles
                    ./modules/home
                    ./modules/dev.nix
                    ./modules/desktop
                    ./modules/obsidian-wiki
                ];
            };
            # Main Laptop
            botzRus2 = {
                system = "aarch64-linux";
                nixpkgs = inputs.aurora.inputs.nixpkgs;
                modules = [
                    ./hosts/botzRus2
                    ./modules/home
                    ./modules/dev.nix
                    ./modules/desktop
                ];
            };
            # Octoprint PC
            huyang = {
                system = "x86_64-linux";
                modules = [
                    ./hosts/huyang
                    ./modules/home
                    ./modules/dev.nix
                    ./modules/base
                ];
            };
            # Remote build LXC
            jesse = {
                system = "x86_64-linux";
                modules = [
                    ./hosts/jesse
                    ./modules/base
                    ./modules/home
                ];
            };
            # Cloud Replacement LXC
            kickback = {
                system = "x86_64-linux";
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

        mkSystem = _: host:
            (host.nixpkgs or nixpkgs).lib.nixosSystem {
                inherit (host) system modules;
                specialArgs = {inherit inputs;};
            };

        # Boots a host's own configuration in a QEMU VM (tests/vm.nix). The LXC hosts can't boot as a VM, and
        # botzRus2's Aurora kernel has no QEMU support, so only the bare-metal x86 hosts get one.
        mkVmTest = name:
            nixpkgs.legacyPackages.${hosts.${name}.system}.testers.runNixOSTest (import ./tests/vm.nix {
                inherit inputs name;
                inherit (hosts.${name}) modules;
            });
    in {
        nixosConfigurations = lib.mapAttrs mkSystem hosts;

        checks.x86_64-linux = lib.genAttrs ["antilles" "huyang"] mkVmTest;
    };
}
