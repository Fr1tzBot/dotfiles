{
    inputs,
    lib,
    pkgs,
    ...
}: {
    imports = [
        inputs.aurora.inputs.apple-silicon.nixosModules.default
        inputs.aurora.nixosModules.default
        inputs.aurora.nixosModules.installed
        ./hardware-configuration.nix
        ./widevine.nix
        ./ccache.nix
        {
            nixpkgs.overlays = [
                inputs.aurora.inputs.apple-silicon.overlays.default
                inputs.aurora.overlays.default
                # Overlays force a local rebuild; libfprint's emulated-driver
                # tests (15s timeout) flake under full build load.
                (_: prev: {
                    libfprint = prev.libfprint.overrideAttrs {
                        doCheck = false;
                        doInstallCheck = false; # tests run in installCheckPhase
                    };
                })
            ];
            aurora.desktop = "minimal";
        }
    ];

    # Initial Aurora config
    # hardware.asahi.enable = true;
    # hardware.asahi.peripheralFirmwareDirectory = null; # TODO: fix, this should be dealt with according to #172 on nixos-apple-silicon
    # hardware.asahi.extractPeripheralFirmware = false;
    # aurora.hardware.edge = true;
    # aurora.hardware.kernel.enable = true;
    # aurora.hardware.graphics.enable = true;
    # aurora.hardware.audio.enable = true;
    # aurora.hardware.firmware.enable = true;
    # aurora.hardware.platform.enable = true;
    # aurora.hardware.substituter.enable = true;

    # The ESP is 499 MB and each Aurora entry (63 MB kernel + 26 MB initrd) fills it at 5 entries
    boot.loader.systemd-boot.configurationLimit = lib.mkForce 3;
    boot.kernelParams = ["hid_apple.fnmode=2"];

    networking.hostName = "botzRus2";
    services.tailscale.enable = true;
    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [9100];

    environment.systemPackages = with pkgs; [
        prusa-slicer
        asahi-bless
    ];

    fileSystems."/media/4tbRaid" = {
        device = "rex.tail8d4bf3.ts.net:/media/4tbRaid";
        fsType = "nfs";
        options = ["x-systemd.automount" "noauto" "x-systemd.idle-timeout=600"];
    };
    environment.sessionVariables.QT_QPA_PLATFORMTHEME = "xdgdesktopportal";

    sops.defaultSopsFile = ../../secrets/botzRus2.yaml;
    sops.secrets.ssh_id_ed25519 = {
        owner = "fritz";
        mode = "0400";
        path = "/home/fritz/.ssh/id_ed25519";
    };

    home-manager.users.fritz = {
        home.file.".ssh/id_ed25519.pub".source = ./id_ed25519.pub;
        xdg.configFile."lan-mouse/config.toml".source = ./lan-mouse.toml;
    };

    system.stateVersion = "26.05"; # Don't mess with this alr bud
}
