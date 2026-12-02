{inputs, ...}: {
    imports = [
        inputs.sops-nix.nixosModules.sops
        ./boot.nix
        ./cli.nix
        ./locale.nix
        ./maintenance.nix
        ./network.nix
        ./nix.nix
        ./security.nix
        ./users.nix
    ];
}
