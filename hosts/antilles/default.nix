{
    config,
    pkgs,
    ...
}: {
    imports = [./hardware-configuration.nix];
    environment.systemPackages = [pkgs.spotify pkgs.google-chrome];
    boot.kernelPackages = pkgs.linuxPackages_latest;
    boot.loader.efi.canTouchEfiVariables = true;
    networking.hostName = "antilles";
    system.stateVersion = "26.05"; # Don't mess with this alr bud
    hardware.cpu.intel.updateMicrocode = true;
    # Apple devices in DFU/recovery mode (e.g. the M1 Air test machine), so irecovery/idevicerestore run without root.
    # libirecovery's own rule is a template (group "myusergroup") and does nothing as shipped.
    services.udev.extraRules = ''
        SUBSYSTEM=="usb", ATTR{idVendor}=="05ac", ATTR{idProduct}=="122[27]|128[0-3]", MODE="0660", GROUP="dialout", TAG+="uaccess"
    '';
    swapDevices = [
        {
            device = "/swap";
        }
    ];
    fileSystems."/home/fritz/mnt" = {
        device = "/dev/disk/by-uuid/62E8-18EA";
        fsType = "exfat";
        noCheck = true;
        options = [
            "uid=1000"
            "gid=100" # "users" group
            "umask=0022" # or dmask=0022,fmask=0133
            "nofail"
            "x-systemd.automount"
            "x-systemd.device-timeout=5s"
            "noauto" # optional: don't mount at boot, only on access
        ];
    };

    sops.defaultSopsFile = ../../secrets/antilles.yaml;
    sops.secrets.ssh_id_ed25519 = {
        owner = "fritz";
        mode = "0400";
        path = "/home/fritz/.ssh/id_ed25519";
    };
    home-manager.users.fritz = {
        home.file.".ssh/id_ed25519.pub".source = ./id_ed25519.pub;
        # Pair new devices here, not in the lan-mouse GUI: this file is read-only
        xdg.configFile."lan-mouse/config.toml".source = ./lan-mouse.toml;
        # Remote control of the live niri session. Localhost only, no VNC auth: reach it through
        # Remmina's SSH tunnel (ssh fritz@antilles.lan, VNC to 127.0.0.1:5900). Needs niri logged in.
        services.wayvnc = {
            enable = true;
            autoStart = true;
            settings = {
                address = "127.0.0.1";
                port = 5900;
            };
        };
    };

    # Offload builds (e.g. git niri) to jesse. Key is root-only; nix-daemon reads it.
    sops.secrets.nix_builder_ssh_key = {};
    nix.distributedBuilds = true;
    nix.settings.builders-use-substitutes = true;
    nix.buildMachines = [
        {
            hostName = "jesse.lan";
            protocol = "ssh-ng";
            sshUser = "nix-ssh";
            sshKey = config.sops.secrets.nix_builder_ssh_key.path;
            systems = ["x86_64-linux"];
            maxJobs = 10;
            speedFactor = 4;
            supportedFeatures = ["big-parallel" "nixos-test" "benchmark"];
        }
    ];
    # Root has no known_hosts; pin jesse's host key so builds can't be redirected to an impostor.
    programs.ssh.knownHosts.jesse = {
        hostNames = ["jesse.lan"];
        publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDl78na9y1o7BGmEzEkXQgtdNL3ExQxUuhXNcclSS/X9";
    };
}
