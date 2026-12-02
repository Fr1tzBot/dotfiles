{ inputs, ... }: {
    imports = [ inputs.home-manager.nixosModules.home-manager ];
    home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "hm-bak";
        overwriteBackup = true;
        users.fritz = ../home/cli.nix;
    };
 }
