{
    config,
    lib,
    pkgs,
    ...
}: let
    cachixPush = pkgs.writeShellApplication {
        name = "cachix-push";
        runtimeInputs = [config.nix.package pkgs.cachix pkgs.coreutils pkgs.gnugrep];
        text = builtins.readFile ../../.github/cachix-push.sh;
    };
in {
    # Flake-only: <nixpkgs> resolves through the flake registry (nixpkgs.flake.setNixPath), so drop channels
    nix.channel.enable = false;
    nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 10d";
    };

    nix.settings = {
        auto-optimise-store = true;
        experimental-features = ["nix-command" "flakes"];
        use-xdg-base-directories = true;
        substituters = ["https://noctalia.cachix.org" "https://fr1tzbot.cachix.org"];
        trusted-public-keys = [
            "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
            "fr1tzbot.cachix.org-1:5cKQ9RYdNyzrYlME2DnGT17jIpOnMoohrxhiLBe7QSI="
        ];
    };

    sops.secrets.cachix_auth_token.sopsFile = ../../secrets/common.yaml;

    systemd.paths.cachix-push = {
        wantedBy = ["paths.target"];
        pathConfig.PathChanged = "/nix/var/nix/profiles";
    };

    systemd.services.cachix-push = {
        description = "Push the system generation to the Cachix cache";
        wants = ["network-online.target"];
        after = ["network-online.target"];
        environment.HOME = "/var/lib/cachix-push";
        # Root opens the store directly, and cachix's Nix 2.34 then remounts the host's /nix/store rw (its unshare
        # fails in the threaded GHC runtime and 2.34 doesn't check). Through the daemon, nothing remounts.
        environment.NIX_REMOTE = "daemon";
        serviceConfig = {
            Type = "oneshot";
            StateDirectory = "cachix-push";
            LoadCredential = "token:${config.sops.secrets.cachix_auth_token.path}";
            Restart = "on-failure";
            RestartSec = "15min";
            Nice = 19;
            IOSchedulingClass = "idle";
        };
        script = ''
            CACHIX_AUTH_TOKEN=$(<"$CREDENTIALS_DIRECTORY/token")
            export CACHIX_AUTH_TOKEN
            exec ${lib.getExe cachixPush} fr1tzbot /nix/var/nix/profiles/system
        '';
    };

    nixpkgs.config.allowUnfree = true;
    programs.nix-ld.enable = true;
    environment.defaultPackages = [];
    documentation.nixos.enable = false;
}
