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
        ../../modules/fingwit
        {
            nixpkgs.overlays = [
                inputs.aurora.inputs.apple-silicon.overlays.default
                inputs.aurora.overlays.default
            ];
            aurora.desktop = "minimal";
        }
    ];

    #Aurora-specific setup
    aurora.diag.enable = true;
    aurora.fexMesa.enable = false;
    aurora.flatpak.enable = false;
    aurora.userpages.enable = false;

    # switch to Low Power Mode automatically on battery
    environment.etc."aurora/power-modes.conf".text = ''
        low_power_mode = battery
    '';

    # The ESP is 499 MB and fills up at 5 Aurora entries
    boot.loader.systemd-boot.configurationLimit = lib.mkForce 3;
    boot.kernelParams = ["hid_apple.fnmode=2"];

    networking.hostName = "botzRus2";
    services.tailscale.enable = true;
    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [9100 9256];

    environment.systemPackages = with pkgs; [
        prusa-slicer
        asahi-bless
    ];

    fileSystems."/media/4tbRaid" = {
        device = "rex.tail8d4bf3.ts.net:/media/4tbRaid";
        fsType = "nfs";
        options = [
            "x-systemd.automount"
            "noauto"
            "x-systemd.idle-timeout=600"
            "x-systemd.after=tailscaled.service"
            "x-systemd.mount-timeout=15s"
        ];
    };
    environment.sessionVariables.QT_QPA_PLATFORMTHEME = "xdgdesktopportal";

    security.pam.services.doas.fprintAuth = true;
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
