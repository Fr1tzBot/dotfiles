{inputs, ...}: {
    imports = [
        inputs.sops-nix.nixosModules.sops
        ./boot.nix
        ./locale.nix
        ./maintenance.nix
        ./network.nix
        ./nix.nix
        ./security.nix
        ./users.nix
    ];
}
