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
        # fr1tzbot: filled by the NixOS build workflow (niri-git, Aurora's fprintd and kernel config, m1n1, ...)
        substituters = ["https://noctalia.cachix.org" "https://fr1tzbot.cachix.org"];
        trusted-public-keys = [
            "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
            "fr1tzbot.cachix.org-1:0hRVNTUyZdrAq7HP3xG7YCjwS5IW0pfF/GOJ47OKh8E="
        ];
    };

    nixpkgs.config.allowUnfree = true;
    programs.nix-ld.enable = true;
    environment.defaultPackages = [];
    documentation.nixos.enable = false;
}
