{inputs, ...}: {
    imports = [inputs.home-manager.nixosModules.home-manager];
    home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        # No backupFileExtension on purpose: if a dfm-deploy copy is still in the way,
        # activation fails and lists it, so no old copies can be left behind.
        users.fritz = ../home/cli.nix;
    };
}
