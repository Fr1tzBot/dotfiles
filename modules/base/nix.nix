{...}: {
    nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 10d";
    };

    nix.settings = {
        auto-optimise-store = true;
        experimental-features = ["nix-command" "flakes"];
        use-xdg-base-directories = true;
        substituters = ["https://noctalia.cachix.org"];
        trusted-public-keys = ["noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="];
    };

    nixpkgs.config.allowUnfree = true;
    programs.nix-ld.enable = true;
    environment.defaultPackages = [];
    documentation.nixos.enable = false;
}
